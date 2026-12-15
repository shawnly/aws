dss-eks/
├── README.md                  How to use everything, step by step
├── infra/
│   └── dss-infra.yaml         Part A: CloudFormation (IAM, EKS, EC2 node groups,
│                              ALB target group + /dss/v1/* and /healthy rule)
├── scripts/
│   ├── cluster-setup.sh       Part A: one-time setup (load balancer controller, gp3 disks)
│   └── deploy-dss.sh          Part B: deploy a DSS version on a fresh database
├── k8s/
│   ├── dss-values.yaml        Helm settings for the DSS and CockroachDB
│   ├── alb-binding.yaml       Connects the DSS pods to your ALB target group
│   └── storageclass-gp3.yaml  Encrypted gp3 disks, deleted with each old database
└── env/
    └── test.env               Test environment settings (copy to prod.env for production)
