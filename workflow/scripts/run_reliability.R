source('R/reliability.R'); library(ggplot2)
a<-commandArgs(TRUE); dir.create(a[3],recursive=TRUE,showWarnings=FALSE); dir.create(a[4],recursive=TRUE,showWarnings=FALSE)
s<-read.csv(file.path(a[1],'summary.csv')); p<-read.csv(file.path(a[1],'profile.csv')); x<-read.csv(file.path(a[2],'fitted.csv')); x<-subset(x,basis=='spline')
stopifnot(nrow(s)==8,nrow(p)==768,all(s$participants==42),all(is.finite(s$VB)),all(is.finite(s$VW)))
g<-list(); q<-list(); e<-list(); t<-list()
for(i in seq_len(nrow(s))) {
 z<-s[i,]; v<-subset(p,device==z$device & representation==z$representation & model==z$model); stopifnot(nrow(v)==96,abs(mean(v$between)-z$VB)<1e-7,abs(mean(v$within)-z$VW)<1e-7)
 for(D in 1:9) { f<-variance_factor(D,z$rho); stopifnot(abs(f-mean(z$rho^abs(outer(seq_len(D),seq_len(D),'-'))))<1e-12); g[[length(g)+1]]<-cbind(z,D=D,factor=f,effective_days=1/f,ficc=reliability(z$VB,z$VW,f),same_components_independent=reliability(z$VB,z$VW,1/D)); q[[length(q)+1]]<-cbind(v,D=D,ficc=reliability(v$between,v$within,f)) }
}
g<-do.call(rbind,g); q<-do.call(rbind,q); g$gain<-ave(g$ficc,g$device,g$representation,g$model,FUN=function(y)c(NA,diff(y)))
for(dev in unique(x$device)) for(rep in c('level','shape')) {
 d<-subset(x,device==dev); d<-d[order(d$subject,d$date,d$minute),]; keys<-unique(d[c('subject','date')]); stopifnot(nrow(d)==96*nrow(keys),all(d$minute==base::rep(seq(0,1425,15),nrow(keys))))
 X<-matrix(d$fitted,ncol=96,byrow=TRUE); if(rep=='shape') X<-X-rowMeans(X)
 for(D in 1:9) {
  means<-list(); within<-numeric(); counts<-integer(); pairs<-integer(); disjoint_error<-numeric()
  for(id in unique(keys$subject)) { ix<-which(keys$subject==id); dates<-as.Date(keys$date[ix]); starts<-which(vapply(seq_along(ix),function(j) j+D-1<=length(ix)&&all(diff(dates[j:(j+D-1)])==1),TRUE)); stopifnot(length(starts)>0)
   M<-t(vapply(starts,function(j) colMeans(X[ix[j:(j+D-1)],,drop=FALSE]),numeric(96))); m<-colMeans(M); means[[id]]<-m; within<-c(within,mean((sweep(M,2,m))^2)); counts<-c(counts,nrow(M)); chosen<-integer(); for(j in starts) if(!length(chosen)||j>=tail(chosen,1)+D) chosen<-c(chosen,j); pairs<-c(pairs,length(chosen)); if(length(chosen)>=2) disjoint_error<-c(disjoint_error,mean((M[match(chosen[1],starts),]-M[match(chosen[2],starts),])^2))
  }
  M<-do.call(rbind,means); B<-mean(sweep(M,2,colMeans(M))^2); W<-mean(within); e[[length(e)+1]]<-data.frame(device=dev,representation=rep,D=D,participants=nrow(M),windows=sum(counts),nonoverlap=sum(pairs),repeat_participants=length(disjoint_error),repeat_rmse=if(length(disjoint_error))sqrt(mean(disjoint_error)) else NA,descriptive_between=B,descriptive_within=W,descriptive_ratio=reliability(B,W,1))
 }
}
e<-do.call(rbind,e)
for(i in seq_len(nrow(s))) for(th in c(.75,.8,.9,.95)) { z<-s[i,]; v<-subset(g,device==z$device & representation==z$representation & model==z$model); hit<-v$D[v$ficc>=th]; t[[length(t)+1]]<-cbind(z[c('device','representation','model')],threshold=th,first=if(length(hit))min(hit) else NA) }; t<-do.call(rbind,t)
for(n in c('global','pointwise','windows','thresholds')) write.csv(switch(n,global=g,pointwise=q,windows=e,thresholds=t),file.path(a[3],paste0(n,'.csv')),row.names=FALSE)
stopifnot(all(g$ficc>=0 & g$ficc<=1),all(g$effective_days>0),all(e$participants==42))
A<-subset(g,model=='AR1'); P<-subset(q,model=='AR1'); saveplot<-function(n,p) for(ext in c('png','pdf')) ggsave(file.path(a[4],paste0(n,'.',ext)),p+theme_bw()+labs(caption='Provisional candidate model; released-time grid'),width=10,height=6,dpi=300)
base<-ggplot(A,aes(D,ficc,color=device))+geom_line()+geom_point()+facet_wrap(~representation)+ylim(0,1)
saveplot('01_primary',ggplot(subset(A,device=='Libre GL' & representation=='level'),aes(D,ficc))+geom_line()+geom_point()+geom_hline(yintercept=.9,linetype=2)+ylim(0,1))
saveplot('02_models',ggplot(g,aes(D,ficc,color=model))+geom_line()+facet_grid(representation~device)+ylim(0,1))
saveplot('03_devices',base); saveplot('04_shape',ggplot(A,aes(D,ficc,color=representation))+geom_line()+facet_wrap(~device)+ylim(0,1))
saveplot('05_pointwise',ggplot(subset(P,D %in% c(1,3,6,9)),aes(minute/60,ficc,color=factor(D)))+geom_line()+facet_grid(representation~device)+ylim(0,1))
saveplot('06_heatmap',ggplot(P,aes(minute/60,D,fill=ficc))+geom_raster()+facet_grid(representation~device)+scale_fill_viridis_c(limits=c(0,1)))
saveplot('07_gain',ggplot(subset(A,D>1),aes(D,gain,color=device))+geom_line()+facet_wrap(~representation))
saveplot('08_variance',ggplot(A,aes(D,VW*factor,color=device))+geom_line()+facet_wrap(~representation))
saveplot('09_effective',ggplot(A,aes(D,effective_days,color=device))+geom_line()+geom_abline(linetype=2)+facet_wrap(~representation))
saveplot('10_empirical',ggplot(A,aes(D,ficc,color='Model'))+geom_line()+geom_line(data=e,aes(y=descriptive_ratio,color='Descriptive (not latent ICC)'))+facet_grid(representation~device)+ylim(0,1)+labs(color=NULL))
saveplot('11_support',ggplot(subset(e,representation=='level'),aes(D,windows,color=device))+geom_line()+geom_point()+geom_line(aes(y=nonoverlap),linetype=2)+labs(y='Windows (solid rolling; dashed disjoint)'))
saveplot('12_thresholds',base+geom_hline(yintercept=c(.75,.8,.9,.95),linetype=2))
writeLines(capture.output(sessionInfo()),file.path(a[3],'session_info.txt'))
