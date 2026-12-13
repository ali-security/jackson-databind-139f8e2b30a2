# Sourced from .travis.yml before_install; exports persist across phases.
# Travis images no longer provide openjdk7 and their bundled Maven (3.9.x)
# needs Java 8+, so install Zulu 7 for the JDK 7 leg and Maven 3.8.8 on all legs.
set -e

BASE_CACERTS="$(find -L "$JAVA_HOME" -name cacerts -type f | head -1)"

if [ "$SEAL_JDK" = "7" ]; then
  ZULU=zulu7.56.0.11-ca-jdk7.0.352-linux_x64
  mkdir -p /tmp/zulu-jdk
  curl -fsSL "https://cdn.azul.com/zulu/bin/${ZULU}.tar.gz" | tar -xz --strip-components=1 -C /tmp/zulu-jdk
  # Zulu 7's bundled CA store is too old for Maven Central; reuse the JDK 8 one.
  cp "$BASE_CACERTS" /tmp/zulu-jdk/jre/lib/security/cacerts
  export JAVA_HOME=/tmp/zulu-jdk
  export PATH="$JAVA_HOME/bin:$PATH"
  export MAVEN_OPTS="-Dhttps.protocols=TLSv1.2 -XX:MaxPermSize=512m"
fi

MVN_VER=3.8.8
curl -fsSL "https://archive.apache.org/dist/maven/maven-3/${MVN_VER}/binaries/apache-maven-${MVN_VER}-bin.tar.gz" | tar -xz -C /tmp
export M2_HOME=/tmp/apache-maven-${MVN_VER}
export PATH="$M2_HOME/bin:$PATH"

java -version
mvn -version
set +e
