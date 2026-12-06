# Audit the supplied grid, not native sensor sampling. No imputation.
audit_archive <- function(archive, out) {
  dir.create(out, recursive=TRUE, showWarnings=FALSE)
  inventory <- unzip(archive, list=TRUE)
  members <- grep('^CGMacros/CGMacros-[0-9]+/CGMacros-[0-9]+[.]csv$', inventory$Name, value=TRUE)
  stopifnot(length(members)>0, !anyDuplicated(members))
  read_member <- function(n) {
    con <- unz(archive,n,open='r'); on.exit(close(con))
    read.csv(con, check.names=FALSE, stringsAsFactors=FALSE, na.strings=c('', 'NA','NaN'))
  }
  bio <- read_member('CGMacros/bio.csv')
  ids <- as.integer(sub('.*CGMacros-([0-9]+)[.]csv$', '\\1', members))
  stopifnot(!anyDuplicated(ids), !anyDuplicated(bio$subject))
  daily <- list(); subjects <- list(); intervals <- list(); fields <- list()
  for (i in seq_along(members)) {
    x <- read_member(members[i]); stopifnot(all(c('Timestamp','Libre GL','Dexcom GL') %in% names(x)))
    fields[[i]] <- data.frame(subject=ids[i], field=names(x), missing=sapply(x,function(v) sum(is.na(v))), rows=nrow(x))
    t <- as.POSIXct(x$Timestamp, format='%Y-%m-%d %H:%M:%S', tz='UTC')
    stopifnot(!anyNA(t), all(format(t,'%Y-%m-%d %H:%M:%S',tz='UTC')==x$Timestamp))
    u <- sort(unique(t)); delta <- as.numeric(diff(u),units='secs'); tab <- table(delta)
    intervals[[i]] <- data.frame(subject=ids[i], seconds=as.numeric(names(tab)), count=as.integer(tab))
    dates <- seq(as.Date(min(t),tz='UTC'),as.Date(max(t),tz='UTC'),by='day')
    day <- as.Date(t,tz='UTC')
    for (device in c('Libre GL','Dexcom GL')) {
      v <- x[[device]]; stopifnot(is.numeric(v) || all(is.na(v)))
      valid <- is.finite(v) & v>=40 & v<=400
      # Duplicated minute bins count once; conflicting values flagged separately.
      bins <- floor(as.numeric(t)/60)
      dup <- duplicated(t) | duplicated(t,fromLast=TRUE)
      conflict <- sum(vapply(split(v[dup],as.character(t[dup])),function(a) length(unique(a[!is.na(a)]))>1,logical(1)))
      vt <- sort(unique(t[valid])); gaps <- as.numeric(diff(vt),units='mins')
      subjects[[length(subjects)+1L]] <- data.frame(subject=ids[i],device=device,rows=nrow(x),missing=sum(is.na(v)),nonfinite_nonmissing=sum(!is.na(v)&!is.finite(v)),out_of_range=sum(is.finite(v)&!valid),valid_rows=sum(valid),duplicate_timestamps=sum(duplicated(t)),conflicting_timestamps=conflict,backward_steps=sum(diff(as.numeric(t))<0),calendar_days=length(dates),span_days=as.numeric(difftime(max(t),min(t),units='days')),valid_span_days=if(length(vt)) as.numeric(difftime(max(vt),min(vt),units='days')) else NA_real_,max_valid_gap_minutes=if(length(gaps)) max(gaps) else NA_real_,fractional_valid=sum(valid & abs(v-round(v))>1e-8,na.rm=TRUE))
      daily[[length(daily)+1L]] <- do.call(rbind,lapply(seq_along(dates),function(j) {
        d <- dates[j]; ix <- day==d; n <- length(unique(bins[ix & valid])); grid <- length(unique(bins[ix])); stopifnot(n<=1440,grid<=1440)
        data.frame(subject=ids[i],device=device,date=as.character(d),grid_minutes=grid,valid_minutes=n,coverage=n/1440,edge_day=j==1L||j==length(dates))
      }))
    }
  }
  s <- do.call(rbind,subjects); d <- do.call(rbind,daily); it <- do.call(rbind,intervals)
  windows <- do.call(rbind,lapply(split(d,list(d$subject,d$device),drop=TRUE),function(a) {
    a <- a[order(a$date),]; stopifnot(all(diff(as.Date(a$date))==1))
    do.call(rbind,lapply(c(.7,.8,.9,1),function(th) {
      r <- rle(a$coverage>=th); lengths <- r$lengths[r$values]
      data.frame(subject=a$subject[1],device=a$device[1],threshold=th,duration=seq_len(max(s$calendar_days)),rolling=vapply(seq_len(max(s$calendar_days)),function(k) sum(pmax(lengths-k+1,0)),numeric(1)),nonoverlap=vapply(seq_len(max(s$calendar_days)),function(k) sum(lengths%/%k),numeric(1)))
    }))
  }))
  windows$eligible <- as.integer(windows$rolling>0)
  windows$two_windows <- as.integer(windows$nonoverlap>=2)
  w <- aggregate(cbind(rolling,nonoverlap,eligible,two_windows)~device+threshold+duration,data=windows,FUN=sum)
  # Aggregate expression above uses complete rows; verify denominator and monotonicity.
  stopifnot(all(w$eligible<=length(ids)),all(w$two_windows<=w$eligible),all(d$coverage>=0 & d$coverage<=1))
  demographics <- do.call(rbind,lapply(c('Age','BMI','A1c PDL (Lab)','Fasting GLU - PDL (Lab)'),function(n) {
    v <- bio[[n]][bio$subject %in% ids]; stopifnot(is.numeric(v)); v <- v[is.finite(v)]
    data.frame(field=n,n=length(v),missing=sum(bio$subject %in% ids)-length(v),mean=if(length(v)) mean(v) else NA_real_,sd=sd(v),median=if(length(v)) median(v) else NA_real_,min=if(length(v)) min(v) else NA_real_,max=if(length(v)) max(v) else NA_real_)
  }))
  sex <- as.data.frame(table(bio$Gender[bio$subject %in% ids],useNA='ifany')); names(sex)<-c('recorded_gender','count')
  linkage <- data.frame(metric=c('trajectory_participants','bio_rows','matched','trajectory_only','bio_only'),count=c(length(ids),nrow(bio),sum(ids%in%bio$subject),sum(!ids%in%bio$subject),sum(!bio$subject%in%ids)))
  outputs <- list(inventory=inventory,participants=s,daily=d,intervals=it,fields=do.call(rbind,fields),windows_by_participant=windows,windows=w,demographics=demographics,gender=sex,linkage=linkage)
  for(n in names(outputs)) write.csv(outputs[[n]],file.path(out,paste0(n,'.csv')),row.names=FALSE,na='')
  writeLines(capture.output(sessionInfo()),file.path(out,'session_info.txt'))
  invisible(outputs)
}
