#include "Character.as"

namespace SaberNero
{
    const uint32 UNIT_TYPE_ID = 'H00E';
    const uint32 ITEM_TYPE_ID = 'I008';
    const uint32 BUFF_TYPE_ID = '0000';
    const string MODEL_PATH = "Characters\\SaberNero\\SaberNero";
    const string ICON_PATH = "Characters\\SaberNero\\ReplaceableTextures\\CommandButtons\\BTNSaberNeroIcon.blp";
    const float SCALE = 2.4f;
    const uint32 D1_TYPE_ID = 'A04Q';
    const uint32 D2_TYPE_ID = 'A04P';
    const uint32 Q_TYPE_ID = 'A038';
    const uint32 W_TYPE_ID = 'A039';
    const uint32 E_TYPE_ID = 'A03A';
    const uint32 R_TYPE_ID = 'A03B';
    const uint32 T_TYPE_ID = 'A03C';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        timer m_regenTimer = nil;
        group m_enumGroup = nil;

        sound m_sndKick = nil;
        sound m_sndGlass = nil;
        sound m_sndQ = nil;
        sound m_sndW = nil;
        sound m_sndE = nil;
        sound m_sndR = nil;
        sound m_sndT = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            this.m_sndKick = Sound::Create( "GeneralSounds\\KickSound1.mp3" );
            this.m_sndGlass = Sound::Create( "GeneralSounds\\GlassShatterSound.mp3" );

            string path = "Characters\\SaberNero\\Sounds\\SaberNeroSound";
            this.m_sndQ = Sound::Create( path + "Q1.mp3" );
            this.m_sndW = Sound::Create( path + "W1.mp3" );
            this.m_sndE = Sound::Create( path + "E1.mp3" );
            this.m_sndR = Sound::Create( path + "R2.mp3" );
            this.m_sndT = Sound::Create( path + "T1.mp3" );

            this.m_spellTrigger = Jass::CreateTrigger();
            TriggerAPI::RegisterUnitEvent
            (
                this.m_spellTrigger,
                Jass::EVENT_UNIT_SPELL_EFFECT,
                u,
                null,
                CallbackFunc( this.OnSpellEffect )
            );

            this.m_regenTimer = Jass::CreateTimer();
            Jass::TimerStart( this.m_regenTimer, 1.f, true, CallbackFunc( this.OnRegenTick ) );
        }

        void OnSpellEffect()
        {
            uint aid = Jass::GetAbilityTypeId( Jass::GetSpellAbility() );

            switch ( aid )
            {
                case Q_TYPE_ID: SpellQ( this ).Start(); break;
                case W_TYPE_ID: SpellW( this ).Start(); break;
                case E_TYPE_ID: SpellE( this ).Start(); break;
                case R_TYPE_ID: SpellR( this ).Start(); break;
                case T_TYPE_ID: SpellT( this ).Start(); break;
            }
        }

        void OnRegenTick()
        {
            if ( this.m_unit == nil || Jass::IsUnitDead( this.m_unit ) ) { return; }

            float hpMax = Jass::GetUnitMaxLife( this.m_unit );
            float hpCur = Jass::GetUnitCurrentLife( this.m_unit );
            Jass::SetUnitCurrentLife( this.m_unit, ( hpMax - hpCur ) * .04f + hpCur );
        }

        void Destroy()
        {
            Jass::RemoveSound( this.m_sndKick );
            Jass::RemoveSound( this.m_sndGlass );
            Jass::RemoveSound( this.m_sndQ );
            Jass::RemoveSound( this.m_sndW );
            Jass::RemoveSound( this.m_sndE );
            Jass::RemoveSound( this.m_sndR );
            Jass::RemoveSound( this.m_sndT );

            Jass::DestroyGroup( this.m_enumGroup );
            Jass::DestroyTrigger( this.m_spellTrigger );
            Jass::PauseTimer( this.m_regenTimer );
            Jass::DestroyTimer( this.m_regenTimer );
            this.m_unit = nil;
        }
    }

    class Spell : SpellInstance
    {
        Hero@ m_hero;

        Spell( Hero@ h )
        {
            super();
            @this.m_hero = @h;
            this.m_enumGroup = h.m_enumGroup;
        }
    }

    class SpellQ : Spell
    {
        SpellQ( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndQ, 100.f, 0.f );
                EffectAPI::Dash( this.m_source );
                StunUnit( this.m_source, .5f );
                Jass::SetUnitTimeScale( this.m_source, 1.5f );
                Jass::SetUnitAnimation( this.m_source, "spell two" );
                War3Image::DisplaceLinear( this.m_source, this.m_angle, this.m_distance, .5f, .01f, false, true );
            }
            else if ( ticks == 50 )
            {
                float angle = Jass::GetUnitFacing( this.m_source );
                float x = Jass::MathPointProjectionX( Jass::GetUnitX( this.m_source ), angle, 200.f );
                float y = Jass::MathPointProjectionY( Jass::GetUnitY( this.m_source ), angle, 200.f );

                for ( int i = 0; i < 2; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\SaberNero\\SaberNeroFireCutEffect.mdl", x, y, .0f, angle, 2.5f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );
                }

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 400.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( u ), Jass::GetUnitY( u ) ) );
                        War3Image::DisplaceLinear( u, GetUnitAngle( this.m_source, u ), 200.f, .3f, .01f, false, false );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellW : Spell
    {
        SpellW( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndW, 100.f, 0.f );
                StunUnit( this.m_source, .4f );
                Jass::SetUnitAnimation( this.m_source, "attack slam" );
            }
            else if ( ticks == 40 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                effect ef;

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\LightningStrike1.mdx", x, y ) );
                ef = EffectAPI::CreateEx( "GeneralEffects\\FuzzyStomp.mdl", x, y, .0f, 270.f, 4.f, 1.f );

                for ( int i = 0; i < 8; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.5f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                float dmg = 250.f + Jass::GetHeroLevel( this.m_source ) * 50.f + Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 450.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                        War3Image::DisplaceLinear( u, GetUnitAngle( this.m_source, u ), 200.f, .25f, .01f, false, false );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellE : Spell
    {
        SpellE( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                Sound::PlayWithVolume( this.m_hero.m_sndE, 100.f, 0.f );
                StunUnit( this.m_source, 1.7f );
                Jass::SetUnitTimeScale( this.m_source, 1.5f );
                Jass::SetUnitAnimation( this.m_source, "Spell Three" );
                War3Image::DisplaceLinear( this.m_source, angle, dist - 150.f, .1f, .015f, false, true );
            }
            else if ( ticks == 10 )
            {
                StunUnit( this.m_target, .35f );
            }
            else if ( ticks >= 35 && ticks <= 140 )
            {
                if ( this.Counter( 0, 35 ) )
                {
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );
                    float dmg = 10.f * Jass::GetHeroLevel( this.m_source );

                    Jass::SetUnitFacing( this.m_source, GetUnitAngle( this.m_source, this.m_target ) );
                    DamageTarget( this.m_source, this.m_target, dmg );
                    StunUnit( this.m_target, .35f );

                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\qqqqq.mdl", targX, targY, 100.f, Jass::GetRandomReal( 0.f, 360.f ), 1.2f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );

                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\RedAftershock.mdx", targX, targY ) );
                    Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Abilities\\Weapons\\FireBallMissile\\FireBallMissile.mdl", this.m_target, "chest" ) );
                }
            }
            else if ( ticks == 170 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                effect ef;
                ef = EffectAPI::CreateEx( "GeneralEffects\\lssdqiu.mdl", targX, targY, .0f, 270.f, 4.f, 1.f );
                EffectAPI::SetTimedLife( ef, 1.f );
                ef = EffectAPI::CreateEx( "GeneralEffects\\moonwrath.mdl", targX, targY, .0f, .0f, 4.f, 1.f );
                EffectAPI::SetTimedLife( ef, 4.f );
                ef = EffectAPI::CreateEx( "GeneralEffects\\apocalypsecowstomp.mdl", targX, targY, .0f, .0f, 1.5f, 1.f );
                Jass::SetSpecialEffectColour( ef, 0xFFFF00FF );

                for ( int i = 0; i < 8; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.5f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }
                float dmg = 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, targX, targY, 400.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellR : Spell
    {
        float m_circle = 800.f;

        SpellR( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndR, 100.f, 0.f );
                StunUnit( this.m_source, 1.85f );
                Jass::SetUnitFacing( this.m_source, this.m_angle );
                Jass::SetUnitAnimation( this.m_source, "spell One" );
            }
            if ( ticks < 80 )
            {
                DisplaceCircular( this.m_owner, this.m_targetX, this.m_targetY, 300.f, this.m_circle, 1.f, "Abilities\\Spells\\Other\\Doom\\DoomDeath.mdl" );
                this.m_circle -= 10.f;
            }
            else if ( ticks == 80 )
            {
                float angle = Jass::GetUnitFacing( this.m_source );
                Jass::SetUnitAnimation( this.m_source, "spell channel one" );
                War3Image::DisplaceLinear( this.m_source, angle, this.m_distance * .4f, .5f, .01f, false, false );
            }
            else if ( ticks == 130 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = Jass::GetUnitFacing( this.m_source );
                effect ef;
                Jass::SetUnitAnimation( this.m_source, "attack slam" );
                Displacer::Unit::Move( this.m_source, angle, ( this.m_distance * .6f ), .6f, .01f, 600.f );
                ef = EffectAPI::CreateEx( "GeneralEffects\\wave.mdl", x, y, 200.f, angle, 2.f, 1.f );
                EffectAPI::SetTimedLife( ef, 3.f );
                ef = EffectAPI::CreateEx( "GeneralEffects\\SlamEffect.mdl", x, y, 50.f, angle, 1.f, 2.f );
                EffectAPI::SetTimedLife( ef, 3.f );

                for ( int i = 0; i < 4; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.5f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }
            }
            else if ( ticks == 185 )
            {
                effect ef = EffectAPI::CreateEx( "GeneralEffects\\FuzzyStomp.mdl", this.m_targetX, this.m_targetY, .0f, 270.f, 6.f, 1.f );
                for ( int i = 0; i < 12; i++ )
                {
                    if ( i < 8 )
                    {
                        ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", this.m_targetX, this.m_targetY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 4.5f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                        Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                        EffectAPI::SetTimedLife( ef, 4.f );
                    }

                    for ( int j = 0; j < 3; j++ )
                    {
                        float efX = Jass::MathPointProjectionX( this.m_targetX, 30.f * i, 200.f + 200.f * j );
                        float efY = Jass::MathPointProjectionY( this.m_targetY, 30.f * i, 200.f + 200.f * j );
                        ef = EffectAPI::CreateEx( "GeneralEffects\\ioncannonbeam.mdl", efX, efY, 50.f, .0f, 10.f, 1.f );
                        Jass::SetSpecialEffectColour( ef, 0xFFFF6400 );
                        Jass::SetSpecialEffectAnimation( ef, "birth" );
                        EffectAPI::SetTimedLife( ef, 1.5f );
                    }
                }

                float dmg = 2000.f + 125.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 800.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 2.f );
                        Displacer::Unit::Move( u, GetUnitAngle( this.m_source, u ), 1000.f, 1, .01f, 600.f );
                    }
                }
                
                this.Release();
            }
        }
    }

    class SpellT : Spell
    {
        SpellT( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 1 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, 4.1f );
                Jass::SetUnitTimeScale( this.m_source, 1.5f );
                Jass::SetUnitAnimation( this.m_source, "Spell Fly Slam" );
                this.m_skipTick = true;
                this.m_tick = 5;
            }
            else if ( ticks == 5 )
            {
                if ( War3Image::DisplaceToTarget( this.m_source, this.m_target, 50.f, 150.f ) )
                {
                    Sound::PlayWithVolume( this.m_hero.m_sndT, 100.f, 0.f );
                    Jass::SetUnitAnimation( this.m_source, "Spell Three" );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\RedAftershock.mdx", Jass::GetUnitX( this.m_source ), Jass::GetUnitY( this.m_source ) ) );
                    this.m_skipTick = false;
                    this.m_tick = 30;
                    return;
                }
            }
            else if ( ticks >= 30 && ticks <= 120 )
            {
                if ( this.Counter( 0, 30 ) )
                {
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dmg = 20.f * Jass::GetHeroLevel( this.m_source );
                    DamageTarget( this.m_source, this.m_target, dmg );
                    Jass::SetUnitFacing( this.m_source, angle );
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\qqqqq.mdl", targX, targY, 100.f, Jass::GetRandomReal( 0.f, 360.f ), 1.2f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\RedAftershock.mdx", targX, targY ) );
                    Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Abilities\\Weapons\\FireBallMissile\\FireBallMissile.mdl", this.m_target, "chest" ) );
                }
            }
            else if ( ticks == 170 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float dmg = 20.f * Jass::GetHeroLevel( this.m_source );
                effect ef;
                Jass::SetUnitTimeScale( this.m_source, 1.f );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\LightningStrike1.mdx", targX, targY ) );

                for ( int i = 0; i < 8; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 4.5f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                DamageTarget( this.m_source, this.m_target, dmg );
                Displacer::Unit::Move( this.m_target, 0, 0, .9f, .01f, 600.f );
                Jass::SetUnitAnimation( this.m_source, "Spell Five" );
            }
            else if ( ticks == 250 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 20.f * Jass::GetHeroLevel( this.m_source );
                effect ef;
                Sound::PlayWithVolume( this.m_hero.m_sndKick, 60.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "Spell One" );
                ef = EffectAPI::CreateEx( "GeneralEffects\\wave.mdl", targX, targY, 200.f, angle, 2.f, 1.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                EffectAPI::SetTimedLife( ef, 3.f );
                ef = EffectAPI::CreateEx( "GeneralEffects\\SlamEffect.mdl", targX, targY, 50.f, angle, 1.f, 2.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                EffectAPI::SetTimedLife( ef, 3.f );

                for ( int i = 0; i < 3; i++ )
                {
                    ef = EffectAPI::CreateEx( "Characters\\SaberNero\\SaberNeroFireCutEffect.mdl", x, y, .0f, angle, 2.5f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );
                }
                
                DamageTarget( this.m_source, this.m_target, dmg );
                EffectAPI::PushWind( this.m_source, this.m_target );
                War3Image::DisplaceLinear( this.m_target, angle, 500.f, 1, .01f, false, false );
            }
            else if ( ticks == 330 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                Jass::SetUnitAnimation( this.m_source, "Attack Slam" );
                EffectAPI::Dash( this.m_source );
                Displacer::Unit::Move( this.m_source, angle, 950.f, .8f, .01f, 600.f );
            }
            else if ( ticks == 410 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float dmg = 180.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                effect ef = EffectAPI::CreateEx( "GeneralEffects\\FuzzyStomp.mdl", targX, targY, .0f, 270.f, 4.f, 1.f );
                Sound::PlayWithVolume( this.m_hero.m_sndGlass, 80.f, 0.f );
                for ( int i = 0; i < 10; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\BlinkNew.mdl", targX, targY, 200.f, 36.f * i, .5f * i, 1.5f - .1f * i );
                    Jass::SetSpecialEffectColour( ef, 0xFF6000FF );
                    EffectAPI::SetTimedLife( ef, 4.f );
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 4.5f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                DamageTarget( this.m_source, this.m_target, dmg );
                StunUnit( this.m_target, 1.f );
                this.Release();
            }
        }
    }

    void Init( unit u )
    {
        if ( u == nil )
        {
            return;
        }

        uint64 hid = Jass::GetHandleId( u );

        if ( !Character::ActiveHeroes.exists( hid ) )
        {
            Character::ActiveHeroes.set( hid, @Hero( u ) );
        }
    }

    void Release( unit u )
    {
        if ( u == nil )
        {
            return;
        }

        uint64 hid = Jass::GetHandleId( u );
        Hero@ heroObj = null;

        if ( Character::ActiveHeroes.get( hid, @heroObj ) && !( heroObj is null ) )
        {
            heroObj.Destroy();
            Character::ActiveHeroes.delete( hid );
        }
    }

    Character::Info GetInfo()
    {
        return Character::Info( UNIT_TYPE_ID, ITEM_TYPE_ID, BUFF_TYPE_ID, ICON_PATH, MODEL_PATH, SCALE );
    }

    void AddData( hashtable ht )
    {
        GetInfo().AddData( ht );
    }
}