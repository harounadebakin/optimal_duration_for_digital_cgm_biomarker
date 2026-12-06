source('R/multilevel.R'); library(ggplot2)
a<-commandArgs(TRUE); dir.create(a[2],recursive=TRUE,showWarnings=FALSE); dir.create(a[3],recursive=TRUE,showWarnings=FALSE); cores<-as.integer(a[4]); x<-read.csv(file.path(a[1],'fitted.csv')); x<-subset(x,basis=='spline'); co<-read.csv(file.path(a[1],'coordinates.csv')); co<-subset(co,basis=='spline')
S<-P<-C<-L<-E<-list(); j<-0
for(dev in c('Libre GL','Dexcom GL')) {
 b<-read.csv(file.path(a[1],paste0('basis_',sub(' GL','',dev),'_spline.csv'))); Q<-as.matrix(b[,-1]); stopifnot(max(abs(crossprod(Q)-diag(ncol(Q))))<1e-8)
 d<-subset(x,device==dev); d<-d[order(d$subject,d$date,d$minute),]; keys<-unique(d[c('subject','date')]); stopifnot(nrow(d)==96*nrow(keys),all(d$minute==rep(b$minute,nrow(keys))))
 X<-matrix(d$fitted,ncol=96,byrow=TRUE); Y<-X%*%Q/sqrt(96); stopifnot(max(abs(Y%*%t(Q)*sqrt(96)-X))<1e-7)
 cc<-subset(co,device==dev); cc<-cc[order(cc$subject,cc$date,cc$coordinate),]; stopifnot(nrow(cc)==length(Y),max(abs(matrix(cc$value,ncol=ncol(Y),byrow=TRUE)-Y))<1e-7)
 g<-make_groups(keys$subject,keys$date)
 for(rep in c('level','shape')) {
  Z<-if(rep=='shape') (X-rowMeans(X))%*%Q/sqrt(96) else Y
  # Shape is projected into the original spline space; constant is in that space.
  j<-j+1; cache<-new.env(); evaluate<-function(r){ key<-sprintf('%.12f',r); if(!exists(key,cache,inherits=FALSE)) assign(key,fit_all(Z,g,r,cores),cache); get(key,cache) }; obj<-function(r) sum(evaluate(r)[,'objective'])
  grid<-seq(-.98,.98,length.out=21); vals<-vapply(grid,obj,0.0); best<-which.min(vals); opt<-optimize(obj,range(grid[pmax(1,best-1):pmin(length(grid),best+1)]),tol=1e-5); rr<-c(grid[best],opt$minimum,0); rho<-rr[which.min(vapply(rr,obj,0.0))]
  f<-evaluate(rho); serial<-fit_all(Z,g,rho,1L); stopifnot(max(abs(f-serial))<1e-8,all(is.finite(f)),all(f[,1:2]>=0))
  for(model in c('AR1','independent')) {
   r<-if(model=='AR1') rho else 0; h<-evaluate(r); B<-Q%*%diag(h[,'b'],ncol(Q))%*%t(Q)*96; W<-Q%*%diag(h[,'w'],ncol(Q))%*%t(Q)*96
   stopifnot(abs(sum(diag(B))/96-sum(h[,'b']))<1e-7,abs(sum(diag(W))/96-sum(h[,'w']))<1e-7,min(eigen(B,symmetric=TRUE,only.values=TRUE)$values)>-1e-7,min(eigen(W,symmetric=TRUE,only.values=TRUE)$values)>-1e-7)
   tag<-data.frame(device=dev,representation=rep,model=model); S[[length(S)+1]]<-cbind(tag,rho=r,VB=sum(h[,'b']),VW=sum(h[,'w']),objective=sum(h[,'objective']),boundary=sum(h[,'fraction']> .99999),participants=length(g),days=nrow(Z))
   C[[length(C)+1]]<-cbind(tag,coordinate=seq_len(nrow(h)),as.data.frame(h)); P[[length(P)+1]]<-cbind(tag,minute=b$minute,mean=as.vector(Q%*%h[,'mean']*sqrt(96)),between=diag(B),within=diag(W))
   E[[length(E)+1]]<-cbind(tag,expand.grid(t1=b$minute,t2=b$minute),between=as.vector(B),within=as.vector(W))
  }
  L[[j]]<-data.frame(device=dev,representation=rep,rho=grid,objective=vals-min(vals))
 }
}
for(n in c('summary','coordinates','profile','surface','likelihood')) {v<-switch(n,summary=S,coordinates=C,profile=P,surface=E,likelihood=L); write.csv(do.call(rbind,v),file.path(a[2],paste0(n,'.csv')),row.names=FALSE)}
s<-do.call(rbind,S); p<-do.call(rbind,P); e<-do.call(rbind,E); l<-do.call(rbind,L); c<-do.call(rbind,C)
saveplot<-function(n,p){p<-p+theme_bw(); for(ext in c('pdf','png')) ggsave(file.path(a[3],paste0(n,'.',ext)),p,width=10,height=6,dpi=300)}
saveplot('01_mean',ggplot(subset(p,model=='AR1'),aes(minute/60,mean,color=device))+geom_line()+facet_wrap(~representation,scales='free_y')+labs(x='Released hour',y='Mean (mg/dL)'))
for(v in c('between','within')) saveplot(paste0('02_',v),ggplot(subset(e,model=='AR1'),aes(t1/60,t2/60,fill=.data[[v]]))+geom_raster()+facet_grid(representation~device)+scale_fill_gradient2()+coord_equal()+labs(x='Released hour',y='Released hour'))
saveplot('03_variance',ggplot(subset(p,model=='AR1'),aes(minute/60))+geom_line(aes(y=between,color='Between'))+geom_line(aes(y=within,color='Within'))+facet_grid(representation~device)+labs(x='Released hour',y='Variance',color=NULL))
saveplot('04_likelihood',ggplot(l,aes(rho,objective))+geom_line()+geom_point()+facet_grid(representation~device,scales='free_y')+labs(y='Relative marginal REML objective'))
saveplot('05_coordinates',ggplot(subset(c,model=='AR1'),aes(coordinate))+geom_line(aes(y=b,color='Between'))+geom_line(aes(y=w,color='Within'))+facet_grid(representation~device,scales='free_y'))
saveplot('06_comparison',ggplot(s,aes(model,VB,fill=model))+geom_col()+facet_grid(representation~device)+labs(y='Integrated between variance'))
writeLines(capture.output(sessionInfo()),file.path(a[2],'session_info.txt'))
