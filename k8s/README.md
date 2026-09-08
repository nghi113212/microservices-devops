## Prerequired
- Having a k8s cluster ( In this Lab, I use minikube)
- Already install a Ingress Controller ( I use Nginx Ingress Controller for this part)

## Step to deploy 
1. First, set up Kafka Broker for event-driven communication between three backend services.
2. Second, provide database-uri in three secret files then apply them
3. Third, continuously apply manifest files for each service
4. Finally, apply two ingress file for traffic routing
