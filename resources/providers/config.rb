# Cookbook:: aerospike
# Provider:: config

include Aerospike::Helper

action :add do
  begin
    user = new_resource.user
    ipaddress = new_resource.ipaddress
    aerospike_ips = new_resource.aerospike_ips

    dnf_package 'aerospike-server-community' do
      action :upgrade
    end

    dnf_package 'aerospike-tools' do
      action :upgrade
    end

    service 'aerospike' do
      service_name 'aerospike'
      ignore_failure true
      supports status: true, reload: true, restart: true, enable: true
      action :nothing
    end

    directory '/var/log/aerospike' do
      owner user
      group user
      mode '0755'
    end

    file '/var/log/aerospike/aerospike.log' do
      owner user
      group user
      mode '0644'
      action :create_if_missing
    end

    template '/etc/aerospike/aerospike.conf' do
      cookbook 'aerospike'
      source 'aerospike.conf.erb'
      owner user
      group user
      mode '0644'
      retries 2
      notifies :restart, 'service[aerospike]'
      variables(
        ipaddress: ipaddress,
        aerospike_ips: aerospike_ips
      )
    end

    # template '/var/rb-sequence-oozie/conf/aerospike.yml' do
    #   cookbook 'aerospike'
    #   source 'rb-sequence-oozie_aerospike.yml.erb'
    #   owner user
    #   group user
    #   mode '0644'
    #   retries 2
    #   notifies :restart, 'service[rb-sequence-oozie]'
    #   variables(
    #     managers: aerospike_managers['aerospike']
    #   )
    # end

    service 'aerospike' do
      action [:enable, :start]
    end

    Chef::Log.info('Aerospike cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    service 'aerospike' do
      service_name 'aerospike'
      ignore_failure true
      supports status: true, enable: true
      action [:stop, :disable]
    end

    directory '/etc/aerospike' do
      recursive true
      action :delete
    end

    directory '/var/log/aerospike' do
      recursive true
      action :delete
    end

    dnf_package 'aerospike-server-community' do
      action :remove
    end

    Chef::Log.info('Aerospike cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end
