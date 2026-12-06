source('R/smoothing.R')
library(ggplot2)
a <- commandArgs(TRUE); inp <- a[1]; out <- a[2]; dir.create(out,recursive=TRUE,showWarnings=FALSE)
read <- function(n) read.csv(file.path(inp,paste0(n,'.csv')))
s <- read('scores'); b <- read('selected'); f <- read('fitted'); d <- read('diagnostics')
f$hour <- f$minute/60; f$residual <- f$glucose-f$fitted
pal <- c(spline='#0072B2',fourier='#D55E00')
theme_set(theme_bw(base_size=11)+theme(legend.position='bottom',panel.grid.minor=element_blank()))
save <- function(n,p) {ggsave(file.path(out,paste0(n,'.png')),p,width=10,height=6,dpi=300); ggsave(file.path(out,paste0(n,'.pdf')),p,width=10,height=6,device='pdf')}
# Choose the day nearest median spline RMSE per device, ties by subject/date.
ex <- do.call(rbind,lapply(split(d[d$basis=='spline',],d$device[d$basis=='spline']),function(z) z[order(abs(z$rmse-median(z$rmse)),z$subject,z$date),][1,]))
write.csv(ex,file.path(out,'example_selection.csv'),row.names=FALSE)
e <- merge(f,ex[,c('subject','device','date')]); e <- e[order(e$hour),]
base <- ggplot(e,aes(hour,fitted,colour=basis))+geom_line()+geom_point(aes(y=glucose),colour='black',size=.7,na.rm=TRUE)+facet_wrap(~device)+scale_colour_manual(values=pal)+labs(x='Released hour',y='Glucose (mg/dL)',colour='Basis')
save('01_observed_smoothed',base+facet_grid(device~basis)); save('08_basis_comparison',base)
for(kind in c('spline','fourier')) {
 z <- b[b$basis==kind,]; raw <- ort <- list()
 for(i in seq_len(nrow(z))) { X <- basis_spec(kind,z$k[i])$X; Q <- as.matrix(read(paste0('basis_',sub(' GL','',z$device[i]),'_',kind))[,-1]); for(j in seq_len(ncol(X))) {raw[[length(raw)+1]] <- data.frame(hour=seq(0,23.75,.25),value=X[,j],index=j,device=z$device[i]); ort[[length(ort)+1]] <- data.frame(hour=seq(0,23.75,.25),value=Q[,j]*sqrt(96),index=j,device=z$device[i])}}
 p <- function(x) ggplot(do.call(rbind,x),aes(hour,value,group=index,colour=index))+geom_line(linewidth=.35)+facet_wrap(~device)+scale_colour_viridis_c()+labs(x='Released hour',y='Basis value',colour='Index')
 save(if(kind=='spline') '02_spline_basis' else '03_fourier_basis',p(raw)); save(paste0('15_orthonormal_',kind),p(ort))
}
for(mode in c('lambda','dimension')) {
 zz <- list(); for(i in seq_len(nrow(ex))) {z <- e[e$device==ex$device[i]&e$basis=='spline',]; z <- z[order(z$minute),]; best <- b[b$device==ex$device[i]&b$basis=='spline',]; vals <- if(mode=='lambda') sort(unique(s$lambda)) else sort(unique(s$k[s$basis=='spline'])); for(v in vals) {k <- if(mode=='dimension') v else best$k; l <- if(mode=='lambda') v else best$lambda; zz[[length(zz)+1]] <- data.frame(hour=z$hour,glucose=z$glucose,fitted=fit_curve(z$glucose,basis_spec('spline',k),l),setting=factor(v,levels=vals),device=z$device)}}
 save(if(mode=='lambda') '04_lambda_effect' else '05_dimension_effect',ggplot(do.call(rbind,zz),aes(hour,fitted,colour=setting))+geom_line(linewidth=.45)+geom_point(aes(y=glucose),colour='black',size=.5,na.rm=TRUE)+facet_wrap(~device)+scale_colour_viridis_d()+labs(x='Released hour',y='Glucose (mg/dL)',colour=mode))
}
save('06_cv_heatmap',ggplot(s,aes(factor(k),factor(lambda),fill=cv_rmse))+geom_tile()+facet_grid(device~basis,scales='free_x')+scale_fill_viridis_c()+labs(x='Basis dimension',y='Scaled lambda',fill='CV RMSE'))
save('07_selection',ggplot(s,aes(lambda,cv_rmse,colour=factor(k)))+geom_line()+geom_point(data=b,aes(lambda,cv_rmse),inherit.aes=FALSE,shape=4,size=4)+scale_x_log10()+facet_grid(device~basis)+scale_colour_viridis_d()+labs(x='Scaled lambda',y='CV RMSE (mg/dL)',colour='Dimension'))
save('09_residuals',ggplot(f,aes(residual,colour=basis))+geom_density(na.rm=TRUE)+facet_wrap(~device)+scale_colour_manual(values=pal)+labs(x='Observed minus fitted (mg/dL)',y='Density'))
for(v in c('peak_error','trough_error','endpoint_error')) save(paste0(if(v=='endpoint_error') '11_' else '10_',v),ggplot(d,aes(basis,.data[[v]],fill=basis))+geom_boxplot()+facet_wrap(~device)+scale_fill_manual(values=pal)+labs(x='Basis',y=paste(v,'(mg/dL)')))
save('12_tradeoff',ggplot(s,aes(cv_rmse,mean_abs_peak_error,colour=basis))+geom_point()+facet_wrap(~device)+scale_colour_manual(values=pal)+labs(x='CV RMSE (mg/dL)',y='Mean absolute peak error (mg/dL)'))
save('13_conditioning',ggplot(s,aes(lambda,min_rcond,colour=factor(k)))+geom_line()+scale_x_log10()+scale_y_log10()+facet_grid(device~basis)+scale_colour_viridis_d()+labs(x='Scaled lambda',y='Minimum reciprocal condition number',colour='Dimension'))
save('14_observed_fitted',ggplot(f,aes(glucose,fitted))+geom_point(alpha=.08,size=.4,na.rm=TRUE)+geom_abline(slope=1,intercept=0,colour='#D55E00')+facet_grid(device~basis)+labs(x='Observed glucose (mg/dL)',y='Fitted glucose (mg/dL)'))
