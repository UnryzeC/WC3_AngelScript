namespace TestCommands
{
    hashtable varHT;
    hashtable gameHT;
    group GroupEnum = nil;
    rect worldBounds = nil;
    timer TMR_ResetCD = nil;

    void Init( hashtable _varHT, hashtable _gameHT )
    {
        varHT = _varHT;
        gameHT = _gameHT;
        worldBounds = Jass::GetWorldBounds();
        GroupEnum = Jass::CreateGroup();

        TriggerAPI::RegisterChatEvent
        (
            Jass::CreateTrigger(),
            "",
            false,
            null,
            function()
            {
                player p = Jass::GetTriggerPlayer( );
                string msg = Jass::GetEventPlayerChatString( );

                if ( msg.length() <= 1 )
                {
                    return;
                }

                int trig = msg[0];

                switch( trig )
                {
                    case '-':
                    {
                        auto commands = msg.substr( 1 ).split( " " );
                        auto cmd = commands[0];
                        auto payload = commands.length() > 1 ? commands[1] : "";

                        if ( cmd == "nc" )
                        {
                            bool toggleMode = true;
                            bool isEnabled = TMR_ResetCD != nil ? Jass::TimerIsPaused( TMR_ResetCD ) : true;

                            if ( TMR_ResetCD == nil )
                            {
                                TMR_ResetCD = Jass::CreateTimer( );
                                toggleMode = false;
                                Jass::TimerStart
                                (
                                    TMR_ResetCD,
                                    .01f,
                                    true,
                                    function( )
                                    {
                                        Jass::GroupEnumUnitsInRect
                                        (
                                            GroupEnum,
                                            worldBounds, 
                                            Jass::Condition
                                            ( 
                                                function( )
                                                {
                                                    return Jass::IsUnitHero( Jass::GetFilterUnit( ) );
                                                }
                                            )
                                        );

                                        for ( unit u = Jass::GroupForEachUnit( GroupEnum ); u != nil; u = Jass::GroupForEachUnit( GroupEnum ) )
                                        {
                                            if ( Jass::GetPlayerId( Jass::GetOwningPlayer( u ) ) >= Jass::PLAYER_NEUTRAL_AGGRESSIVE ) { continue; }
                                            Jass::UnitResetCooldown( u );
                                        }
                                    }
                                );
                            }

                            Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 10.f, isEnabled ? "|c0000FF00No-CoolDown Mode Operation Enabled!" : "|c00ff0000No-CoolDown Mode Operation Disabled!" );

                            if ( !toggleMode ) { return; }

                            Jass::TimerIsPaused( TMR_ResetCD ) ? Jass::ResumeTimer( TMR_ResetCD ) : Jass::PauseTimer( TMR_ResetCD );
                        }
                        else if ( cmd == "nocreep" )
                        {
                            bool isNoCreep = Jass::LoadBoolean( varHT, 'bool', 'ncrp' );

                            if ( isNoCreep )
                            {
                                Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c00ff0000Creeps on mid will no longer spawn.|r" );
                            }
                            else
                            {
                                Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c0000ff00Creeps on mid will start to spawn.|r" );
                            }

                            Jass::SaveBoolean( varHT, 'bool', 'ncrp', !isNoCreep );
                        }
                        else if ( cmd == "testunit" )
                        {
                            Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c0000ff00Test unit created.|r" );
                            Jass::CreateUnit( Jass::Player( Jass::PLAYER_NEUTRAL_AGGRESSIVE ), 'tstu', 0.f, -500.f, 270.f );
                        }
                        else if ( cmd == "gold" )
                        {
                            Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c0000ff00Gold provided.|r" );
                            Jass::SetPlayerState( p, Jass::PLAYER_STATE_RESOURCE_GOLD, 100000000 );
                        }
                        else if ( cmd == "level" && payload != "" )
                        {
                            Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c0000ff00Level provided.|r" );
                            Jass::SetHeroLevel( Jass::GetUnitSelected( p ), Jass::S2I( payload ), false );
                        }

                        break;
                    }
                }
            }
        );
    }
}