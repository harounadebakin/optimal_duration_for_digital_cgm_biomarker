options(warn=2)
out<-'results/estimator_refinement/readiness'; dir.create(out,recursive=TRUE,showWarnings=FALSE)
x<-subset(read.csv('results/smoothing/fitted.csv'),basis=='spline')
for(dev in c('Libre GL','Dexcom GL')){d<-x[x$device==dev,]; d<-d[order(d$subject,d$date,d$minute),]; k<-unique(d[c('subject','date')]); X<-matrix(d$fitted,ncol=96,byrow=TRUE); stopifnot(nrow(X)==nrow(k),all(d$minute==rep(seq(0,1425,15),nrow(k)))); for(rep in c('level','shape')){A<-if(rep=='shape') X-rowMeans(X) else X; z<-refund::mfpca.face(Y=A,id=as.integer(factor(k$subject)),twoway=FALSE); saveRDS(list(evalues=z$evalues,efunctions=z$efunctions,npc=z$npc,pve=z$pve,sigma2=z$sigma2),file.path(out,paste0('mfpca_',sub(' GL','',dev),'_',rep,'.rds')))}}
