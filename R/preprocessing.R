# Released-time grid only. No imputation, smoothing or reliability estimation.
preprocess <- function(archive, out, audit_file, durations=1:9, minimum=41L) {
  dir.create(out, recursive=TRUE, showWarnings=FALSE)
  a <- read.csv(audit_file, stringsAsFactors=FALSE)
  a$eligible <- tolower(as.character(a$eligible)) == 'true'
  members <- grep('^CGMacros/CGMacros-([0-9]+)/CGMacros-\\1[.]csv$', unzip(archive,list=TRUE)$Name, value=TRUE, perl=TRUE)
  stopifnot(length(members)==45L, !anyDuplicated(members))
  curves <- list(); windows <- list(); cohorts <- list(); runs <- list()
  for (m in members) {
    subject <- basename(dirname(m)); con <- unz(archive,m,open='r')
    x <- tryCatch(read.csv(con,check.names=FALSE,na.strings=c('','NA','NaN')),finally=close(con))
    t <- as.POSIXct(x$Timestamp,format='%Y-%m-%d %H:%M:%S',tz='UTC')
    stopifnot(!anyNA(t),all(format(t,'%Y-%m-%d %H:%M:%S',tz='UTC')==x$Timestamp),all(format(t,'%S',tz='UTC')=='00'))
    date <- format(t,'%Y-%m-%d',tz='UTC'); minute <- as.integer(format(t,'%H',tz='UTC'))*60L+as.integer(format(t,'%M',tz='UTC'))
    for (device in unique(a$device)) {
      d <- a[a$subject==subject & a$device==device & a$eligible,]; d <- d[order(d$date),]
      v <- x[[device]]; valid <- is.finite(v)&v>=40&v<=400
      for (j in seq_len(nrow(d))) {
        ix <- which(date==d$date[j]&valid); grid <- seq(0,1425,15)
        y <- v[ix][match(grid,minute[ix])]
        stopifnot(sum(!is.na(y))==d$valid_grid[j],sum(!is.na(y))>=87,!is.na(y[1]),!is.na(y[96]))
        curves[[length(curves)+1L]] <- data.frame(subject=subject,device=device,date=d$date[j],minute=grid,glucose=y,observed=!is.na(y))
      }
      dates <- as.Date(d$date); run <- cumsum(c(TRUE,diff(dates)!=1))[seq_along(dates)]
      longest <- if(length(run)) max(table(run)) else 0L
      runs[[length(runs)+1L]] <- data.frame(subject,device,longest=as.integer(longest))
      for (r in unique(run)) {
        dd <- dates[run==r]
        for (k in durations) if(length(dd)>=k) {
          starts <- seq_len(length(dd)-k+1L)
          windows[[length(windows)+1L]] <- data.frame(subject,device,duration=k,start=as.character(dd[starts]),end=as.character(dd[starts+k-1L]),nonoverlap=(starts-1L)%%k==0L)
        }
      }
    }
  }
  g <- do.call(rbind,curves); w <- do.call(rbind,windows); r <- do.call(rbind,runs)
  for (device in unique(r$device)) {
    z <- r[r$device==device,]; supported <- durations[vapply(durations,function(k) sum(z$longest>=k)>=minimum,logical(1))]
    if(!length(supported)) stop('No supported duration for ',device)
    D <- max(supported); z$maximum_duration <- D; z$included <- z$longest>=D; cohorts[[length(cohorts)+1L]] <- z
  }
  cohort <- do.call(rbind,cohorts)
  stopifnot(nrow(g)==96L*sum(a$eligible),!anyDuplicated(g[c('subject','device','date','minute')]),all(as.integer(as.Date(w$end)-as.Date(w$start))==w$duration-1L))
  w$fixed_cohort <- cohort$included[match(paste(w$subject,w$device),paste(cohort$subject,cohort$device))]
  for (n in c('g','w','cohort','a')) write.csv(get(n),file.path(out,switch(n,g='trajectories.csv',w='windows.csv',cohort='cohort.csv',a='daily.csv')),row.names=FALSE,na='')
  writeLines(capture.output(sessionInfo()),file.path(out,'session_info.txt'))
}
