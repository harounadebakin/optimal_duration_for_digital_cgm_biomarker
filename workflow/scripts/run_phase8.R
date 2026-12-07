options(warn=2)
source('R/multilevel.R'); source('R/optimized_bcd.R')
source('R/phase8.R')
library(ggplot2)
out <- 'results/phase8'; figs <- 'results/figures/phase8'; ck <- 'results/phase8_checkpoints'
for(p in c(out,figs,ck)) dir.create(p,recursive=TRUE,showWarnings=FALSE)
x <- subset(read.csv('results/smoothing/fitted.csv'),basis=='spline' & device=='Libre GL'); x <- x[order(x$subject,x$date,x$minute),]; keys <- unique(x[c('subject','date')]); X <- matrix(x$fitted,ncol=96,byrow=TRUE); Q <- as.matrix(read.csv('results/smoothing/basis_Libre_spline.csv')[,-1]); g <- make_groups(keys$subject,keys$date); Y <- X%*%Q/sqrt(96)
stopifnot(length(g)==42,nrow(X)==nrow(keys),all(is.finite(Y)),all(x$minute==rep(seq(0,1425,15),nrow(keys))),max(abs(crossprod(Q)-diag(ncol(Q))))<1e-8)
fit <- function(m) phase8_fit(Y,g,m)
ref <- fit(rep(1L,42)); old <- subset(read.csv('results/reliability/global.csv'),device=='Libre GL' & representation=='level' & model=='AR1'); old <- old[order(old$D),]; stopifnot(max(abs(ref[paste0('D',1:9)]-old$ficc))<1e-6)
# Export normalization checks on the actual retained MFPCA eigenfunctions.
mp <- list(); for(p in list.files('results/estimator_refinement/readiness',pattern='^mfpca_.*[.]rds$',full.names=TRUE)) { z<-readRDS(p); for(l in names(z$evalues)){ E<-z$efunctions[[l]]; ev<-z$evalues[[l]]; stopifnot(nrow(E)==96,ncol(E)==length(ev),all(is.finite(E)),all(ev>=0)); G<-crossprod(E)/96; mp[[length(mp)+1]]<-data.frame(file=basename(p),level=l,retained=sum(ev),grid_trace=sum(ev*diag(G)),norm_error=max(abs(G-diag(ncol(E)))),pve=unname(z$pve[[l]]),residual=unname(z$sigma2)) }}
stopifnot(length(mp)==8); atomic_csv(do.call(rbind,mp),file.path(out,'mfpca_checks.csv'))
# Independent production stream; fixed weights before parallel execution.
RNGkind("L'Ecuyer-CMRG"); set.seed(20261206); invisible(replicate(100,tabulate(sample.int(42,42,replace=TRUE),42))); W<-replicate(2000,tabulate(sample.int(42,42,replace=TRUE),42)); stopifnot(all(colSums(W)==42))
inputs<-c('R/phase8.R','R/optimized_bcd.R','R/multilevel.R','workflow/scripts/run_phase8.R','results/smoothing/fitted.csv','results/smoothing/basis_Libre_spline.csv','results/reliability/global.csv'); signature<-list(md5=tools::md5sum(inputs),weights=W,subjects=names(g),R=R.version.string)
manifest<-file.path(ck,'manifest.rds'); if(file.exists(manifest)) stopifnot(identical(readRDS(manifest),signature)) else atomic_rds(signature,manifest)
atomic_csv(data.frame(subject=names(g),W,check.names=FALSE),file.path(out,'weights.csv'))
# Default serial; explicit maximum two workers, reduced if available RAM is low.
requested<-as.integer(Sys.getenv('CGM_CORES','1')); stopifnot(is.finite(requested),requested>=1); workers<-min(2L,requested); mem<-readLines('/proc/meminfo'); avail<-as.numeric(sub('.*: *([0-9]+).*','\\1',grep('^MemAvailable:',mem,value=TRUE))); if(length(avail)!=1||!is.finite(avail)||avail<2500000) workers<-1L
cat('Workers:',workers,' available KiB:',avail,'\n'); flush.console()
# Compare serial and parallel on distinct pilot weights before production.
serial<-lapply(1:2,function(j)fit(W[,j])); par<-parallel::mclapply(1:2,function(j)fit(W[,j]),mc.cores=workers,mc.set.seed=FALSE); stopifnot(isTRUE(all.equal(serial,par,tolerance=1e-10)))
path<-function(j)file.path(ck,sprintf('rep_%04d.rds',j)); valid<-function(j){v<-readRDS(path(j)); stopifnot(identical(v$id,as.integer(j)),identical(v$weights,W[,j]),length(v$value)==12,all(is.finite(v$value)),all(v$value[paste0('D',1:9)]>=0 & v$value[paste0('D',1:9)]<=1)); v$value}
done<-which(file.exists(vapply(1:2000,path,''))); if(length(done)) invisible(lapply(done,valid)); todo<-setdiff(1:2000,done); start<-proc.time()[3]; cat('Resuming with',length(done),'completed\n'); flush.console()
for(batch in split(todo,ceiling(seq_along(todo)/workers))){ a<-parallel::mclapply(batch,function(j){v<-fit(W[,j]); stopifnot(all(is.finite(v))); atomic_rds(list(id=as.integer(j),weights=W[,j],value=v),path(j)); TRUE},mc.cores=workers,mc.set.seed=FALSE); stopifnot(all(vapply(a,identical,TRUE,TRUE))); done<-c(done,batch); elapsed<-proc.time()[3]-start; cat(length(done),'/2000; elapsed seconds',round(elapsed),' ETA seconds',round(elapsed*(2000-length(done))/(length(done)-length(setdiff(1:2000,todo)))),'\n'); flush.console() }
B<-do.call(rbind,lapply(1:2000,valid)); atomic_csv(data.frame(replicate=1:2000,B),file.path(out,'bootstrap.csv')); H<-B[,paste0('D',1:9)]; r<-unname(ref[paste0('D',1:9)]); q<-max(0,quantile(apply(sweep(H,2,r),1,max),.95,type=1)); lower<-pmax(0,r-q); tab<-data.frame(D=1:9,estimate=r,lower_simultaneous=lower,lower_pointwise=apply(H,2,quantile,.025),upper_pointwise=apply(H,2,quantile,.975),sd=apply(H,2,sd)); atomic_csv(tab,file.path(out,'inference.csv')); hit<-which(vapply(1:9,function(d)all(lower[d:9]>=.9),TRUE)); atomic_csv(data.frame(threshold=.9,minimum=if(length(hit))min(hit) else NA,critical=q,status='conditional candidate estimator; released-time only'),file.path(out,'decision.csv'))
# Disjoint reference: longest contiguous block per participant, first tie; first D days vs remaining days. No overlap.
A<-list(); P<-list(); for(id in unique(keys$subject)){ ix<-which(keys$subject==id); dates<-as.Date(keys$date[ix]); runs<-split(ix,cumsum(c(TRUE,diff(dates)!=1))); run<-runs[[which.max(lengths(runs))]]; for(D in 1:min(9,length(run)-1)){ a<-colMeans(X[run[1:D],,drop=FALSE]); b<-colMeans(X[run[(D+1):length(run)],,drop=FALSE]); e<-a-b; A[[length(A)+1]]<-data.frame(subject=id,D=D,reference_days=length(run)-D,rmse=sqrt(mean(e^2)),mae=mean(abs(e)),maxdev=max(abs(e)),correlation=if(sd(a)>0&&sd(b)>0)cor(a,b) else NA); P[[length(P)+1]]<-data.frame(subject=id,D=D,minute=seq(0,1425,15),difference=e) }}
A<-do.call(rbind,A); P<-do.call(rbind,P); atomic_csv(A,file.path(out,'agreement.csv')); atomic_csv(P,file.path(out,'agreement_pointwise.csv')); S<-aggregate(cbind(rmse,mae,maxdev,correlation,reference_days)~D,A,mean,na.action=na.pass); S$n<-as.integer(table(A$D)[as.character(S$D)]); atomic_csv(S,file.path(out,'agreement_summary.csv'))
plot_save<-function(n,p)for(ext in c('png','pdf'))ggsave(file.path(figs,paste0(n,'.',ext)),p+theme_bw()+labs(caption='Conditional candidate estimator; released-time grid'),width=10,height=6,dpi=300)
plot_save('01_inference',ggplot(tab,aes(D,estimate))+geom_ribbon(aes(ymin=lower_pointwise,ymax=upper_pointwise),alpha=.15)+geom_line()+geom_point()+geom_line(aes(y=lower_simultaneous),linetype=2)+geom_hline(yintercept=.9)+scale_x_continuous(breaks=1:9)+labs(y='Functional ICC',x='Consecutive days'))
long<-data.frame(D=factor(rep(1:9,each=nrow(H))),ficc=as.vector(H)); plot_save('02_bootstrap',ggplot(long,aes(D,ficc))+geom_boxplot()+labs(x='Consecutive days',y='Bootstrap fICC'))
plot_save('03_agreement',ggplot(A,aes(factor(D),rmse))+geom_boxplot()+labs(x='Consecutive days',y='Disjoint reference RMSE (mg/dL)'))
plot_save('04_reference',ggplot(S,aes(D,reference_days))+geom_line()+geom_point()+labs(y='Mean reference days',x='Consecutive days'))
plot_save('05_bias',ggplot(aggregate(difference~D+minute,P,mean),aes(minute/60,difference,color=factor(D)))+geom_line()+labs(x='Released-time hour',y='Mean difference (mg/dL)',color='Days'))
plot_save('06_gain',ggplot(tab[-1,],aes(D,diff(tab$estimate)))+geom_line()+geom_point()+labs(x='Consecutive days',y='Incremental fICC gain'))
writeLines(capture.output(sessionInfo()),file.path(out,'session_info.txt'))
