# given an specific aws credentials in environment variables
# create the aws credentials and config files needed to assume a role
# Usage: source aws_configure.sh
echo 'Create the AWS credentials and config files needed to assume a role in safe place'
relative_credentials_folder=./aws
aws_credentials_folder=$(cd "$(dirname "$relative_credentials_folder")"; pwd -P)/$(basename "$relative_credentials_folder")

mkdir -p $aws_credentials_folder
if [ -f $aws_credentials_folder/credentials ]; then
    rm $aws_credentials_folder/credentials
fi
if [ -f $aws_credentials_folder/config ]; then
    rm $aws_credentials_folder/config
fi

export AWS_SHARED_CREDENTIALS_FILE=$aws_credentials_folder/credentials
export AWS_CONFIG_FILE=$aws_credentials_folder/config
export AWS_ROLE_SESSION_NAME="aws-runner-session-$(date +%s)"
export PROFILE_AWS=$AWS_PROFILE
export REGION_AWS=$AWS_REGION
# set the credentials in the aws credentials file

if [ -z $AWS_ROLE_ARN ]; then
    echo "AWS_ROLE_ARN is unset, skipping role assumption"
    export AWS_PROFILE=default
    aws configure set aws_access_key_id $AWS_ACCESS_KEY_ID 
    aws configure set aws_secret_access_key $AWS_SECRET_ACCESS_KEY
    aws configure set region $AWS_DEFAULT_REGION

else
    echo "AWS_ROLE_ARN is set, assuming role"
    aws configure set source_profile $AWS_SOURCE_PROFILE
    aws configure set aws_access_key_id $AWS_ACCESS_KEY_ID --profile $AWS_SOURCE_PROFILE
    aws configure set aws_secret_access_key $AWS_SECRET_ACCESS_KEY  --profile $AWS_SOURCE_PROFILE
    aws configure set region $AWS_DEFAULT_REGION


    aws configure set role_arn $AWS_ROLE_ARN
    aws configure set role_session_name $AWS_ROLE_SESSION_NAME
    aws sts assume-role --role-arn $AWS_ROLE_ARN --role-session-name $AWS_ROLE_SESSION_NAME > /tmp/aws-creds.json
fi


# unset all AWS_* variables to avoid conflicts
unset $(printenv | grep "^AWS_" | awk -F'=' '{print $1}')

# set the credentials in the aws credentials file
export AWS_SHARED_CREDENTIALS_FILE=$aws_credentials_folder/credentials
export AWS_CONFIG_FILE=$aws_credentials_folder/config
export AWS_REGION=$REGION_AWS

if [ "$PROFILE_AWS" == "developer" ]; then
    export AWS_PROFILE=$PROFILE_AWS
else
    unset AWS_PROFILE
fi
unset PROFILE_AWS
unset REGION_AWS

