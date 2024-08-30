#!/usr/bin/env bash

# 查看是否支持通配符批量删除索引（false=支持，true=不支持）
# curl -X GET "${elastic_host}/_cluster/settings?pretty=true"
# 修改为支持
# curl -H "Content-Type: application/json" -X PUT "${elastic_host}/_cluster/settings?pretty=true" -d '{"persistent": {"action.destructive_requires_name": "false"}}'

set -xe
elastic_host="127.0.0.1:9200"

function clean_by_days () {
    for i in {7..14}; do
        expire_days=$(date +"%Y.%m.%d" -d "-${i} days")
        curl -X DELETE "${elastic_host}/filebeat-7.2.0-${expire_days}*?pretty=true"
    done
}

function clean_by_index () {
    # 查看索引，排序后忽略最后7天索引
    indexs=$(curl --insecure -s "http://${elastic_host}/_cat/indices?v=false" | grep filebeat-7.2.0 | awk '{print $3}' | sort | head -n -7)
    for index in ${indexs}; do
        curl -X DELETE "${elastic_host}/${index}?pretty=true"
    done
}

clean_by_index
