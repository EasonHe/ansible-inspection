# Ansible 只读巡检框架

本项目用于通过 Ansible 执行只读巡检，并生成 raw 原始数据、HTML 完整报告、TXT 简明报告和 summary.json。

## 重要约束

严禁修改远端任何配置和内容。

禁止：
- systemctl restart/reload/start/stop
- kubectl apply/delete/patch/edit/scale/rollout restart
- helm install/upgrade/uninstall
- rm -rf、sed -i、tee、echo >、cat >
- lineinfile、blockinfile、replace、service、systemd、yum、apt、dnf 等变更类模块

允许：
- 查询状态
- 读取日志
- kubectl get/describe/logs/exec 只读命令
- redis-cli info/cluster info/cluster nodes/slowlog get
- nginx -t
- curl/ping/TCP 连通性检查

## 使用方式

1. 修改 `inventory/hosts.ini`，填写当前环境主机。
2. 修改 `inventory/group_vars/*.yml`，填写当前环境巡检配置。
3. 运行只读检查：

```bash
bash scripts/check_readonly_guard.sh .
```

4. 执行巡检：

```bash
ansible-playbook -i inventory/hosts.ini playbooks/site.yml -b --become-method=sudo
```

sudo 需要密码时：

```bash
ansible-playbook -i inventory/hosts.ini playbooks/site.yml -b --become-method=sudo -K
```

## 输出结果

```text
reports/<env_code>/<timestamp>/
├── raw/
├── html/inspection_report.html
├── txt/inspection_summary.txt
└── summary.json
```

`latest` 软链接指向当前环境最近一次报告。
