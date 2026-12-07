source('R/multilevel.R'); source('R/optimized_bcd.R')
out <- 'results/estimator_refinement/diagnostics'; dir.create(out,recursive=TRUE,showWarnings=FALSE); unlink(file.path(out,'status.txt'))
fit <- function(Y,g,m=rep(1,length(g)),fixed=NULL){ev<-function(r) fast_all(Y,g,r,1L,m); obj<-function(r) sum(ev(r)[,'objective']); if(is.null(fixed)){grid<-seq(-.98,.98,length.out=21); j<-which.min(vapply(grid,obj,0.0)); o<-optimize(obj,range(grid[max(1,j-1):min(21,j+1)]),tol=1e-5); r<-c(grid[j],o$minimum,0); r<-r[which.min(vapply(r,obj,0.0))]} else r<-fixed; h<-ev(r); c(rho=r,VB=sum(h[,'b']),VW=sum(h[,'w']))}
curve <- function(z) sapply(1:9,function(D){h<-seq_len(D-1); a<-(D+2*sum((D-h)*z['rho']^h))/D^2; unname(z['VB']/(z['VB']+a*z['VW']))})
x<-subset(read.csv('results/smoothing/fitted.csv'),basis=='spline'); ans<-list(); lags<-list(); mf<-list(); checks<-list()
for(dev in c('Libre GL','Dexcom GL')){
 d<-x[x$device==dev,]; d<-d[order(d$subject,d$date,d$minute),]; keys<-unique(d[c('subject','date')]); X<-matrix(d$fitted,ncol=96,byrow=TRUE); Q<-as.matrix(read.csv(file.path('results/smoothing',paste0('basis_',sub(' GL','',dev),'_spline.csv')))[,-1]); g<-make_groups(keys$subject,keys$date); stopifnot(nrow(d)==96*nrow(keys),length(g)==42,max(abs(crossprod(Q)-diag(ncol(Q))))<1e-8)
 c0<-colSums(Q)/sqrt(96); stopifnot(abs(sum(c0^2)-1)<1e-8); U<-qr.Q(qr(matrix(c0,ncol=1)),complete=TRUE); Q0<-Q%*%U; stopifnot(max(abs(colSums(Q0[,-1,drop=FALSE])))<1e-8)
 for(rep in c('level','shape')){
 A<-if(rep=='shape') X-rowMeans(X) else X; Y<-A%*%Q/sqrt(96); Z<-A%*%Q0/sqrt(96); if(rep=='shape') Z<-Z[,-1,drop=FALSE]; stopifnot(max(abs(rowSums(Y^2)-rowSums(Z^2)))<1e-7)
 for(basis in c('original','constant_aligned','independent')){z<-fit(if(basis=='original') Y else Z,g,fixed=if(basis=='independent') 0 else NULL); ans[[length(ans)+1]]<-data.frame(device=dev,representation=rep,basis=basis,D=1:9,rho=z['rho'],VB=z['VB'],VW=z['VW'],ficc=curve(z),row.names=NULL)}
 # MFPCA benchmark: refund implementation, explicit failure rather than substitution.
 t<-tryCatch(refund::mfpca.face(Y=A,id=as.integer(factor(keys$subject)),twoway=FALSE),error=function(e)e)
 saveRDS(t,file.path(out,paste0('mfpca_',sub(' GL','',dev),'_',rep,'.rds')))
 mf[[length(mf)+1]]<-data.frame(device=dev,representation=rep,status=if(inherits(t,'error')) conditionMessage(t) else 'returned; inspect eigenvalue scaling and truncation',fields=paste(names(t),collapse=';'))
 cat(dev,rep,'completed\n'); flush.console()
 }
}
a<-do.call(rbind,ans); write.csv(a,file.path(out,'basis_sensitivity.csv'),row.names=FALSE); write.csv(do.call(rbind,mf),file.path(out,'mfpca_status.csv'),row.names=FALSE)
i<-read.csv('results/estimator_refinement/stage_bcd/influence.csv'); influence<-do.call(rbind,lapply(seq_len(nrow(i)),function(j){z<-unlist(i[j,c('rho','VB','VW')]); cbind(i[j,],D=1:9,ficc=curve(z))})); write.csv(influence,file.path(out,'influence_duration.csv'),row.names=FALSE)
l<-read.csv('results/estimator_refinement/stage_bcd/lag_diagnostics.csv'); write.csv(l,file.path(out,'lag_diagnostics.csv'),row.names=FALSE)
library(ggplot2); plots<-list(basis=ggplot(a,aes(D,ficc,colour=basis))+geom_line()+geom_point()+facet_grid(representation~device)+geom_hline(yintercept=.9,linetype=2)+labs(x='Consecutive days',y='Functional ICC'), influence=ggplot(influence,aes(D,ficc,group=subject))+geom_line(alpha=.2)+facet_grid(representation~device)+labs(x='Consecutive days',y='Leave-one-participant-out functional ICC'),lag=ggplot(l,aes(lag))+geom_line(aes(y=observed,colour='Observed'))+geom_point(aes(y=observed,colour='Observed'))+geom_line(aes(y=expected,colour='AR(1)'))+facet_grid(representation~device)+labs(x='Calendar-day lag',y='Integrated semivariance (mg/dL squared)',colour=NULL))
for(n in names(plots)){p<-plots[[n]]+theme_bw()+labs(caption='Provisional released-time analysis; actual CGMacros data'); ggsave(file.path(out,paste0(n,'.png')),p,width=10,height=6,dpi=300); ggsave(file.path(out,paste0(n,'.pdf')),p,width=10,height=6)}
writeLines(capture.output(sessionInfo()),file.path(out,'session_info.txt')); writeLines('Diagnostics executed; scientific review required before pilot',file.path(out,'status.txt'))
