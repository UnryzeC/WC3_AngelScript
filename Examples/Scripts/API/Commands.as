namespace Commands
{
    hashtable varHT;
    hashtable gameHT;

    void Init( hashtable _varHT, hashtable _gameHT )
    {
        varHT = _varHT;
        gameHT = _gameHT;

        TriggerAPI::RegisterChatEvent
        (
            Jass::CreateTrigger(),
            "",
            false,
            null,
            function()
            {
                player p = Jass::GetTriggerPlayer( );
                int pid = Jass::GetPlayerId( p );
                int p_team = Jass::GetPlayerTeam( p );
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

                        if ( cmd == "save" )
                        {
                            SaveUnitAxis( varHT, p, true );
                        }
                        else if ( cmd == "t" )
                        {
                            int p_hid = Jass::GetHandleId( p );

                            if ( !Jass::LoadBoolean( varHT, p_hid, 'ISTP' ) ) { return; }

                            int tpCD = Jass::LoadInteger( gameHT, p_hid, 'tptm' );
                            unit hero = Jass::LoadUnitHandle( varHT, 'pher', pid );

                            if ( IsUnitCCed( hero ) || Jass::IsUnitPaused( hero ) )
                            {
                                Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c0000ffffUnable to teleport!" );
                            }
                            else
                            {
                                if ( tpCD == 0 )
                                {
                                    timer tmr = Jass::CreateTimer( );
                                    int hid = Jass::GetHandleId( tmr );

                                    Jass::SavePlayerHandle( gameHT, hid, '+ply', p );
                                    Jass::SaveInteger( gameHT, p_hid, 'tptm', 30 );

                                    TeleportToSavedLocation( varHT, p );

                                    Jass::TimerStart
                                    (
                                        tmr,
                                        1.f,
                                        true, 
                                        function( )
                                        {
                                            timer tmr = Jass::GetExpiredTimer( );
                                            int hid = Jass::GetHandleId( tmr );
                                            player p = Jass::LoadPlayerHandle( gameHT, hid, '+ply' );
                                            int p_hid = Jass::GetHandleId( p );
                                            int cd = Jass::LoadInteger( gameHT, p_hid, 'tptm' ) - 1;

                                            if ( cd > 0 )
                                            {
                                                Jass::SaveInteger( gameHT, p_hid, 'tptm', cd );
                                            }
                                            else
                                            {
                                                Jass::SaveInteger( gameHT, p_hid, 'tptm', 0 );
                                                Jass::PauseTimer( tmr );
                                                Jass::FlushChildHashtable( gameHT, hid );
                                                Jass::DestroyTimer( tmr );
                                            }
                                        }
                                    );
                                }
                                else
                                {
                                    Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c00ffff00Teleportation Cooldown: " + tpCD + " seconds|r|c00ff0000!|r" );
                                }
                            }

                            break;
                        }
                        else if ( cmd == "combinations" )
                        {
                            Jass::DisplayTimedTextToPlayer
                            (
                                p, 
                                0.f,
                                0.f,
                                10.f,
                                "*Mithril Shield+Champion Belt = |c0000ff00Gold Shield|r
                                *u's Axe + Ninja's Slipper = |c0000ff00Minotaur's Axe|r
                                *Speed Boots + Ninja's Slipper = |c0000ff00Blink Boots|r
                                *Red Stone + Ninja's Slipper + Champion Belt = |c0000ff00Gold Medal|r
                                *Red Stone + Red Stone = |c0000ff00Crystal|r
                                *Mithril Shield + u's Axe = |c0000ff00Sword of King|r
                                *Red Tablet + Stealth Cap = |c0000ff00Stealth Scroll|r"
                            );
                        }
                        else if ( cmd == "1" )
                        {
                            bool isShow = Jass::LoadBoolean( varHT, 'schp', pid );

                            if ( !isShow )
                            {
                                Jass::DisplayTextToPlayer( p, 0, 0, "Health display by text is: |c0000ffffOn|r" );
                            }
                            else
                            {
                                Jass::DisplayTextToPlayer( p, 0, 0, "Health display by text is: |c00ff0000Off|r" );
                            }

                            Jass::SaveBoolean( varHT, 'schp', pid, !isShow );
                        }
                        else if ( cmd == "2" )
                        {
                            bool isTP = Jass::LoadBoolean( varHT, 'escb', pid );

                            if ( !isTP )
                            {
                                Jass::DisplayTextToPlayer( p, 0, 0, "Push ESC to save current position function is: |c0000ffffActivated|r" );
                            }
                            else
                            {
                                Jass::DisplayTextToPlayer( p, 0, 0, "Push ESC to save current position function is: |c00ff0000Deactivated|r" );
                            }

                            Jass::SaveBoolean( varHT, 'escb', pid, !isTP );
                        }
                        else if ( cmd == "3" )
                        {
                            int p_hid = Jass::GetHandleId( p );

                            Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c0000ffffDisplaying the saved position" );
                            if ( Jass::GetLocalPlayer( ) == p )
                            {
                                PingMinimap( p, Jass::LoadReal( varHT, p_hid, '+tpX' ), Jass::LoadReal( varHT, p_hid, '+tpY' ), false );
                            }
                        }
                        else if ( cmd == "4" )
                        {
                            Jass::DisplayTimedTextToPlayer( p, .0f, .0f, 5.f, "|c0000ffffDisplaying the saved position" );

                            if ( Jass::GetLocalPlayer( ) == p )
                            {
                                for ( int i = 0; i < Jass::PLAYER_NEUTRAL_AGGRESSIVE; i++ )
                                {
                                    player p_other = Jass::Player( i ); if ( p == p_other || !Jass::IsPlayerAlly( p, p_other ) || Jass::GetPlayerSlotState( p ) != Jass::PLAYER_SLOT_STATE_PLAYING ) { continue; }
                                    int p_hid = Jass::GetHandleId( p_other );
                                    PingMinimap( p, Jass::LoadReal( varHT, p_hid, '+tpX' ), Jass::LoadReal( varHT, p_hid, '+tpY' ), false );
                                }
                            }
                        }
                        else if ( cmd == "commands" )
                        {
                            Jass::DisplayTextToPlayer( p, 0.f, 0.f, "|c0080ff00-testcommands|r: |c0000ffffDisplays available test commands|r.
                            |c0080ff00-camera 50~250|r: |c0000ffffMap camera distance change|r.
                            |c0080ff00-combinations|r: |c0000ffffA list of item combinations|r.
                            |c0080ff00-T|r: |c0000ffffTeleports you to the saved location ( Requires 8 bosses killed )|r.
                            |c0080ff00-1|r: |c0000ffffWrites exact amount of hp of target if his hp exceeds 10000|r.
                            |c0080ff00-2|r: |c0000ffffPush ESC button 2 times to save your current position|r.
                            |c0080ff00-3|r: |c0000ffffShows the location where you saved|r.
                            |c0080ff00-4|r: |c0000ffffShows the location where you and your teammates saved|r.
                            |c0080ff00-clear|r: |c0000ffffClears text messages from chat|r.
                            |c0080ff00-Contacts|r: |c0000ffffDisplays Map Maker and Contact information|r." );
                        }
                        else if ( cmd == "testcommands" )
                        {
                            Jass::DisplayTextToPlayer( p, 0.f, 0.f, "|c0080ff00-nc|r: |c0000ffffRemoves cooldowns on abilities|r.
                            |c0080ff00-heroes|r: |c0000ffffGrants you all heroes available in the game|r.
                            |c0080ff00-gold|r: |c0000ffffGrants you 100000000 gold when used|r.
                            |cFFFFCC00-level XX|r: |c0000ffffSets the level of selected u to XX|r.
                            |c0080ff00-nocreep|r: |c0000ffffStops mobs spawning on mid|r.
                            |c0080ff00-testunit|r: |c0000ffffSpawns a unit, that has a lot of hp|r." );
                        }
                        else if ( cmd == "contacts" )
                        {
                            Jass::DisplayTextToPlayer( p, 0.f, 0.f, "|cFFFFCC00Map Maker and Contact Info:|r Unryze ( https://vk.com/acfwc3 / https://vendev.info/ )

                            |cFFFFCC00Helpers:|r Andutrache, Nelu_o, Maou, Sanyabane and Saasura" );
                        }
                        else if ( cmd == "non" || cmd == "noff" )
                        {
                            bool isEnable = cmd == "non";

                            if ( isEnable )
                            {
                                Jass::DisplayTextToPlayer( p, .0f, .0f, "|c0000FF00Notifications have been enabled!" );
                            }
                            else
                            {
                                Jass::DisplayTextToPlayer( p, .0f, .0f, "|c00ff0000Notifications have been disabled!" );
                            }
                            
                            Jass::SaveBoolean( varHT, Jass::GetHandleId( p ), 'ntfc', isEnable );
                        }
                        else if ( cmd == "clear" )
                        {
                            if ( Jass::GetLocalPlayer( ) == p ) { Jass::ClearTextMessages( ); }
                        }

                        break;
                    }
                }                
            }
        );
    }
}