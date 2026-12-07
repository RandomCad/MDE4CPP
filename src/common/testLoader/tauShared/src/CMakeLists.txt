CMAKE_MINIMUM_REQUIRED(VERSION 4.0)

PROJECT(tauShared C)

IF(NOT CMAKE_BUILD_TYPE)
    SET(CMAKE_BUILD_TYPE Debug)
ENDIF(NOT CMAKE_BUILD_TYPE)
SET(CMAKE_DEBUG_POSTFIX d)

string(REPLACE "\\" "/" MDE4CPP_HOME $ENV{MDE4CPP_HOME})

# Tau headers are delivered by the gradle task "deliverTau"
INCLUDE_DIRECTORIES(${MDE4CPP_HOME}/application/include)

ADD_LIBRARY(${PROJECT_NAME} SHARED tau_shared.c)
# TAU_SHARED_BUILD exports the registry; users of this library define TAU_SHARED
TARGET_COMPILE_DEFINITIONS(${PROJECT_NAME} PRIVATE TAU_SHARED_BUILD)

#-----------------------------------------------------
# DELIVERING binaries to ${MDE4CPP_HOME}
#-----------------------------------------------------

INSTALL(TARGETS ${PROJECT_NAME}
	RUNTIME DESTINATION ${MDE4CPP_HOME}/application/test
	LIBRARY DESTINATION ${MDE4CPP_HOME}/application/test
	ARCHIVE DESTINATION ${MDE4CPP_HOME}/application/lib
)
