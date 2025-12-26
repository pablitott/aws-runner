# aws ec2 create-image --instance-id i-xxxxxxxxxxxxxxxxx --name "MyAMI-$(date +%Y%m%d%H%M%S)" --description "AMI created by GitLab CI"
aws_image_id="ami-0209d523a6e962956"
#"ami-01a1d742097ae69d6" 
#   "ami-019bc95549c507d5c"
 aws_instance_type="t3.micro"
      aws_key_name="aws_runner"
aws_security_group="sg-07fed2a97b0fb339e"
aws_subnet_id="subnet-035fe5e7a11b92293"
aws_instance_name="aws_instance_runner-$(date +%Y%m%d%H%M%S)"

###############################################################################################
# run instance
# Launches  the  specified number of instances using an AMI for which you have permissions.
aws ec2 run-instances \
    --image-id $aws_image_id \
    --instance-type $aws_instance_type \
    --key-name $aws_key_name \
    --security-group-ids $aws_security_group \
    --subnet-id $aws_subnet_id \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$aws_instance_name}]" \
    --count 1 \
    --associate-public-ip-address

################################################################################################
# aws ec2 terminate-instances --instance-ids i-xxxxxxxxxxxxxxxxx
# aws ec2 describe-instances --filters "Name=tag:Name,Values=aws_instance_runner-20230920123456"
# aws ec2 describe-instances --instance-ids i-xxxxxxxxxxxxxxxxx
# aws ec2 describe-instances --query "Reservations[*].Instances[*].[InstanceId,State.Name,Tags[?Key=='Name'].Value|[0],PublicIpAddress]" --output table

###############################################################################################
# detach instances from autoscaling group
# Note: --should-decrement-desired-capacity makes the autoscaling group reduce its desired capacity by the number of instances detached.
# If you don't use this option, the autoscaling group will launch new instances to replace the ones you detached.
aws autoscaling detach-instances --instance-ids i-008dbbec179ca6a84, i-00767cb8eded675cd --autoscaling-group-name aws_gitlab_runner_autoscaling --should-decrement-desired-capacity