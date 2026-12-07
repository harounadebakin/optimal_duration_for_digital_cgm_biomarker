source('R/multilevel.R'); source('R/optimized.R')
args<-commandArgs(TRUE); out<-args[1]; dir.create(out,recursive=TRUE,showWarnings=FALSE)
x<-subset(read.csv('results/smoothing/fitted.csv'),basis=='spline'); rows<-list(); timing<-list()
for(dev in c('Libre GL','Dexcom GL')) {
 b<-read.csv(file.path('results/smoothing',paste0('basis_',sub(' GL','',dev),'_spline.csv'))); Q<-as.matrix(b[,-1]); d<-subset(x,device==dev); d<-d[order(d$subject,d$date,d$minute),]; keys<-unique(d[c('subject','date')]); X<-matrix(d$fitted,ncol=96,byrow=TRUE); g<-make_groups(keys$subject,keys$date)
 for(rep in c('level','shape')) {
 Y<-(if(rep=='shape') X-rowMeans(X) else X)%*%Q/sqrt(96)
 for(r in c(-.98,-.3,0,.1,.3,.98)) {
 cat(dev,rep,r,'\n'); flush.console()
 t1<-system.time(old<-fit_all(Y,g,r,1L))[['elapsed']]; t2<-system.time(new<-fast_all(Y,g,r,1L))[['elapsed']]
 rows[[length(rows)+1]]<-data.frame(device=dev,representation=rep,rho=r,coordinate=seq_len(ncol(Y)),old_b=old[,'b'],new_b=new[,'b'],old_w=old[,'w'],new_w=new[,'w'],old_mean=old[,'mean'],new_mean=new[,'mean'],old_objective=old[,'objective'],new_objective=new[,'objective'])
 timing[[length(timing)+1]]<-data.frame(device=dev,representation=rep,rho=r,original_seconds=t1,optimized_seconds=t2)
 write.csv(do.call(rbind,rows),file.path(out,'equivalence.csv'),row.names=FALSE); write.csv(do.call(rbind,timing),file.path(out,'timing.csv'),row.names=FALSE)
 }
 }
}
z<-do.call(rbind,rows); for(k in c('b','w','mean','objective')) {err<-abs(z[[paste0('old_',k)]]-z[[paste0('new_',k)]]); print(c(field=k,max=max(err))); stopifnot(all(err<=1e-4+1e-5*abs(z[[paste0('old_',k)]])))}
writeLines(capture.output(sessionInfo()),file.path(out,'session_info.txt')); writeLines('PASS',file.path(out,'status.txt'))
