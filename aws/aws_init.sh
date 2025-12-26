# Initialize AWS variables based on the specified profile
# given an specific aws credentials and config files
#   create the environment variables needed to assume a role
#   unset the shared credentials and config file to allow terraform to work with the assumed role
# Usage: source aws_init.sh
if [ -z $1 ]; then
    echo "AWS_PROFILE is unset, setting to default aws-runner"
    export AWS_PROFILE=aws-runner
    export AWS_REGION=us-gov-east-1
    export AWS_DEFAULT_REGION=$AWS_REGION
else
    export AWS_PROFILE=$1
    echo "AWS_PROFILE is set"
fi

export PROFILE_AWS=$AWS_PROFILE
# unset all AWS_* variables to avoid conflicts
unset $(printenv | grep "^AWS_" | awk -F'=' '{print $1}')

export AWS_PROFILE=$PROFILE_AWS
unset PROFILE_AWS

echo "reading the AWS environment from the default aws config and credentials files"
# export AWS_PROFILE=developer
# retrieve values from the aws config
export AWS_SOURCE_PROFILE=$(aws configure get source_profile --profile $AWS_PROFILE)
if [ -z $AWS_SOURCE_PROFILE ]; then
    echo "AWS_SOURCE_PROFILE is unset"
    unset AWS_SOURCE_PROFILE
else
    echo "AWS_SOURCE_PROFILE is set"
fi
export AWS_ROLE_ARN=$(aws configure get role_arn --profile $AWS_PROFILE)
export AWS_REGION=$(aws configure get region --profile $AWS_PROFILE)
export AWS_DEFAULT_REGION=$AWS_REGION
export AWS_ROLE_SESSION_NAME="aws-runner-session-$(date +%s)"
export AWS_ROLE_ARN=$(aws configure get role_arn --profile $AWS_PROFILE)
if [ -z $AWS_ROLE_ARN ]; then
    echo "AWS_ROLE_ARN is unset"
    unset AWS_ROLE_ARN
    unset AWS_ROLE_SESSION_NAME
    # retrieve values from the aws credentials
    export AWS_SECRET_ACCESS_KEY=$(aws configure get aws_secret_access_key )
    export AWS_ACCESS_KEY_ID=$(aws configure get aws_access_key_id)
else
    echo "AWS_ROLE_ARN is set"
    # retrieve values from the aws credentials
    export AWS_SECRET_ACCESS_KEY=$(aws configure get aws_secret_access_key --profile $AWS_SOURCE_PROFILE)
    export AWS_ACCESS_KEY_ID=$(aws configure get aws_access_key_id --profile $AWS_SOURCE_PROFILE)
fi



