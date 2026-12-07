source('R/multilevel.R'); source('R/optimized_bcd.R')
out<- 'results/estimator_refinement/stage_bcd'; dir.create(out,recursive=TRUE,showWarnings=FALSE)
unlink(file.path(out,'status.txt')); options(warn=1)
writeout<-function(x,n) write.csv(x,file.path(out,paste0(n,'.csv')),row.names=FALSE)
fit_rho<-function(Y,g,m=rep(1,length(g))) {
 cache<-new.env(); ev<-function(r){k<-sprintf('%.12f',r); if(!exists(k,cache,inherits=FALSE)) assign(k,fast_all(Y,g,r,1L,m),cache); get(k,cache)}
 obj<-function(r) sum(ev(r)[,'objective']); grid<-seq(-.98,.98,length.out=21); v<-vapply(grid,obj,0.0); j<-which.min(v); o<-optimize(obj,range(grid[max(1,j-1):min(21,j+1)]),tol=1e-5); r<-c(grid[j],o$minimum,0); r<-r[which.min(vapply(r,obj,0.0))]; list(rho=r,fit=ev(r),grid=data.frame(rho=grid,objective=v))
}
# Independent dense block covariance, direct GLS and restricted likelihood at fitted parameters.
dense_check<-function(y,g,r,b,w){n<-length(y); H<-matrix(0,n,n); for(z in g) H[z$idx,z$idx]<-b+w*r^z$lag; A<-solve(H); mu<-sum(A%*%y)/sum(A); e<-y-mu; q<-drop(crossprod(e,A%*%e)); ld<-as.numeric(determinant(H,logarithm=TRUE)$modulus); c(mean=mu,objective=ld+log(sum(A))+q-(n-1))}
x<-subset(read.csv('results/smoothing/fitted.csv'),basis=='spline'); old<-read.csv('results/multilevel/summary.csv'); oc<-read.csv('results/multilevel/coordinates.csv'); S<-M<-V<-L<-I<-F<-C<-list(); set.seed(20261206)
for(dev in c('Libre GL','Dexcom GL')){
 d<-subset(x,device==dev); d<-d[order(d$subject,d$date,d$minute),]; keys<-unique(d[c('subject','date')]); X<-matrix(d$fitted,ncol=96,byrow=TRUE); Q<-as.matrix(read.csv(file.path('results/smoothing',paste0('basis_',sub(' GL','',dev),'_spline.csv')))[,-1]); g<-make_groups(keys$subject,keys$date); stopifnot(nrow(d)==96*nrow(keys),max(abs(crossprod(Q)-diag(ncol(Q))))<1e-8)
 for(rep in c('level','shape')){
 cat(dev,rep,'\n'); flush.console(); Y<-(if(rep=='shape') X-rowMeans(X) else X)%*%Q/sqrt(96); tag<-data.frame(device=dev,representation=rep); t<-system.time(z<-fit_rho(Y,g))[['elapsed']]; h<-z$fit; ref<-subset(old,device==dev & representation==rep & model=='AR1'); rc<-subset(oc,device==dev & representation==rep & model=='AR1'); rc<-rc[order(rc$coordinate),]; S[[length(S)+1]]<-cbind(tag,rho=z$rho,old_rho=ref$rho,VB=sum(h[,'b']),old_VB=ref$VB,VW=sum(h[,'w']),old_VW=ref$VW,objective=sum(h[,'objective']),old_objective=ref$objective,seconds=t)
 C[[length(C)+1]]<-cbind(tag,coordinate=seq_len(ncol(Y)),new_b=h[,'b'],old_b=rc$b,new_w=h[,'w'],old_w=rc$w)
 stopifnot(abs(z$rho-ref$rho)<1e-4,abs(sum(h[,'objective'])-ref$objective)<.01,abs(sum(h[,'b'])-ref$VB)<.1,abs(sum(h[,'w'])-ref$VW)<.1)
 for(k in seq_len(ncol(Y))){if(sum(h[k,c('b','w')])>0){v<-dense_check(Y[,k],g,z$rho,h[k,'b'],h[k,'w']); V[[length(V)+1]]<-cbind(tag,coordinate=k,mean_error=v['mean']-h[k,'mean'],objective_error=v['objective']-h[k,'objective'])}}
 for(j in 1:3){ids<-sample(seq_along(g),length(g),replace=TRUE); m<-tabulate(ids,length(g)); idx<-unlist(lapply(g[ids],`[[`,'idx')); gg<-make_groups(rep(seq_along(ids),lengths(lapply(g[ids],`[[`,'idx'))),keys$date[idx]); a<-fit_rho(Y,g,m); b<-fit_rho(Y[idx,,drop=FALSE],gg); err<-max(abs(a$fit-b$fit)); M[[length(M)+1]]<-cbind(tag,replicate=j,rho_error=abs(a$rho-b$rho),max_error=err); stopifnot(abs(a$rho-b$rho)<1e-4,all(abs(a$fit-b$fit)<=1e-3+1e-4*abs(b$fit)))}
 # Within-cluster contrasts: observed vs model-implied covariance of differences.
 for(lag in 1:8){pairs<-do.call(rbind,lapply(g,function(q){p<-which(q$lag==lag & upper.tri(q$lag),arr.ind=TRUE); cbind(q$idx[p[,1]],q$idx[p[,2]])})); if(nrow(pairs)>0){D<-Y[pairs[,1],,drop=FALSE]-Y[pairs[,2],,drop=FALSE]; L[[length(L)+1]]<-cbind(tag,lag=lag,pairs=nrow(D),observed=mean(rowSums(D^2))/2,expected=sum(h[,'w'])*(1-z$rho^lag)); if(lag==1){K<-crossprod(D)/(2*nrow(D)); off<-K-diag(diag(K)); F[[length(F)+1]]<-cbind(tag,offdiag_fraction=sqrt(sum(off^2)/sum(K^2)),shape_constant_variance=sum((colSums(Q)/sqrt(96))^2*(h[,'b']+h[,'w'])))}}}
 # Leave-one-participant-out influence; fixed smoothing representation.
 for(i in seq_along(g)){m<-rep(1,length(g)); m[i]<-0; a<-fit_rho(Y,g,m); I[[length(I)+1]]<-cbind(tag,subject=names(g)[i],rho=a$rho,VB=sum(a$fit[,'b']),VW=sum(a$fit[,'w']))}
 for(n in c('S','M','V','L','I','F','C')) writeout(do.call(rbind,get(n)),switch(n,S='full_equivalence',M='multiplicity',V='dense_check',L='lag_diagnostics',I='influence',F='cross_coordinate',C='coordinate_equivalence'))
 }
}
v<-do.call(rbind,V); stopifnot(max(abs(v$mean_error))<1e-5,max(abs(v$objective_error))<1e-4)
writeLines(capture.output(sessionInfo()),file.path(out,'session_info.txt')); writeLines('PASS: numerical gates only; scientific diagnostics require review',file.path(out,'status.txt'))
