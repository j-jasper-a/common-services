require "yaml"

Dir.chdir(File.expand_path("..", __dir__))
if ARGV.first == "up" && !File.file?("backup-pathao-enterprise-local-latest.sql")
  abort "Place the local development backup at backup-pathao-enterprise-local-latest.sql"
end

config = YAML.safe_load(File.read("../pathao/engine/config.yml"), aliases: true)
databases = {
  "database" => ["commerce", "ENGINE_CORE_DB_PASSWORD"],
  "chat_database" => ["commerce_chat", "ENGINE_CHAT_DB_PASSWORD"],
  "auxiliary_database" => ["commerce_auxiliary", "ENGINE_AUX_DB_PASSWORD"]
}

environment = databases.to_h do |section, (name, variable)|
  database = config.fetch(section)
  password = database["password"]
  unless database["name"] == name && database["username"] == name &&
         password.is_a?(String) && !password.empty?
    abort "Expected #{section} to use database and login #{name} with a password"
  end

  [variable, password]
end

exec(environment, "docker", "compose", *ARGV)
