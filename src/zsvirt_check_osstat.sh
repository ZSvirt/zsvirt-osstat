#!/bin/sh
LOG_DATE_FILE=/var/run/getosstat/date_last_execute

systemctl status zsvirt-osstat.service >/dev/null
if [ $? -ne 0 ];then
        exit 1
fi

if [ ! -f ${LOG_DATE_FILE} ];then
        exit 0
fi

lastExecTime=$(cat ${LOG_DATE_FILE})

if [ "x$lastExecTime" = "x" ];then
	#check one more time if datefile is being writed
	sleep 0.1
	lastExecTime=$(cat ${LOG_DATE_FILE})
        if [ "x$lastExecTime" = "x" ];then
        	#if cannot get lastExecTime, time check will not pass.just return failed.
                exit 1
        fi
fi

nowTime="$(date +%s)"

#Compare the current system time and system time last executed if more than one hour
if [ $((${nowTime} - ${lastExecTime})) -lt -3600 -o $((${nowTime} - ${lastExecTime})) -gt 3600 ];then
	exit 1
fi


exit 0
