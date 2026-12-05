if(NOT NO_NETWORK)
    add_library(NetplayFiles STATIC
        NetworkInterface.h
        ProtocolDefinitions.h
        ProtocolPackages.h
        platform_enet/NetPeerENet.cpp
        platform_enet/NetPeerENet.h
    )

    target_link_libraries(NetplayFiles PRIVATE enet)
    if (WIN32)
        # WinSock2 libs, required by ENet on Windows
        target_link_libraries(NetplayFiles PRIVATE ws2_32 winmm)
    endif()

    if (USE_STEAM)
        target_sources(NetplayFiles PRIVATE
            platform_steam/NetPeerSteam.cpp
            platform_steam/NetPeerSteam.h
        )
        target_compile_definitions(NetplayFiles PUBLIC USE_STEAM_NETWORKING)
        target_link_libraries(NetplayFiles PUBLIC Steamworks::Steamworks)
    endif()

    target_compile_features(NetplayFiles PUBLIC cxx_std_11)
endif()
