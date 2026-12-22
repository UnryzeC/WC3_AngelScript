#include "Character.as"

namespace ToonoShiki
{
    const uint32 UNIT_TYPE_ID = 'H00B';
    const uint32 ITEM_TYPE_ID = 'I01J';
    const uint32 BUFF_TYPE_ID = '0000';
    const string MODEL_PATH = "Characters\\ToonoShiki\\ToonoShiki";
    const string ICON_PATH = "Characters\\ToonoShiki\\ReplaceableTextures\\CommandButtons\\BTNToonoShikiIcon.blp";
    const float SCALE = 1.4f;
    const uint32 D_TYPE_ID = 'A02X';
    const uint32 Q_TYPE_ID = 'A02U';
    const uint32 W_TYPE_ID = 'A02V';
    const uint32 E_TYPE_ID = 'A02W';
    const uint32 R_TYPE_ID = 'A02Y';
    const uint32 T_TYPE_ID = 'A02Z';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndKick = nil;
        sound m_sndGlass = nil;
        sound m_sndD1 = nil;
        sound m_sndQ1 = nil;
        sound m_sndW1 = nil;
        sound m_sndE2 = nil;
        sound m_sndE3 = nil;
        sound m_sndR1 = nil;
        sound m_sndR2 = nil;
        sound m_sndR3 = nil;
        sound m_sndT1 = nil;
        sound m_sndT2 = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            this.m_sndKick = Sound::Create( "GeneralSounds\\KickSound1.mp3" );
            this.m_sndGlass = Sound::Create( "GeneralSounds\\GlassShatterSound.mp3" );

            string path = "Characters\\ToonoShiki\\Sounds\\ToonoShikiSound";
            this.m_sndD1 = Sound::Create( path + "V1.mp3" );
            this.m_sndQ1 = Sound::Create( "Characters\\NanayaShiki\\Sounds\\NanayaShikiSpellQ.mp3" );
            this.m_sndW1 = Sound::Create( path + "W1.mp3" );
            this.m_sndE2 = Sound::Create( path + "E2.mp3" );
            this.m_sndE3 = Sound::Create( path + "E3.mp3" );
            this.m_sndR1 = Sound::Create( path + "R1.mp3" );
            this.m_sndR2 = Sound::Create( path + "R2.mp3" );
            this.m_sndR3 = Sound::Create( path + "R3.mp3" );
            this.m_sndT1 = Sound::Create( path + "T1.mp3" );
            this.m_sndT2 = Sound::Create( path + "T2.mp3" );

            this.m_spellTrigger = Jass::CreateTrigger();
            TriggerAPI::RegisterUnitEvent
            (
                this.m_spellTrigger,
                Jass::EVENT_UNIT_SPELL_EFFECT,
                u,
                null,
                CallbackFunc( this.OnSpellEffect )
            );
        }

        void OnSpellEffect()
        {
            uint aid = Jass::GetAbilityTypeId( Jass::GetSpellAbility() );

            switch ( aid )
            {
                case D_TYPE_ID: SpellD( this ).Start(); break;
                case Q_TYPE_ID: SpellQ( this ).Start(); break;
                case W_TYPE_ID: SpellW( this ).Start(); break;
                case E_TYPE_ID: SpellE( this ).Start(); break;
                case R_TYPE_ID: SpellR( this ).Start(); break;
                case T_TYPE_ID: SpellT( this ).Start(); break;
            }
        }

        void Destroy()
        {
            Jass::RemoveSound( this.m_sndKick );
            Jass::RemoveSound( this.m_sndGlass );
            Jass::RemoveSound( this.m_sndD1 );
            Jass::RemoveSound( this.m_sndQ1 );
            Jass::RemoveSound( this.m_sndW1 );
            Jass::RemoveSound( this.m_sndE2 );
            Jass::RemoveSound( this.m_sndE3 );
            Jass::RemoveSound( this.m_sndR1 );
            Jass::RemoveSound( this.m_sndR2 );
            Jass::RemoveSound( this.m_sndR3 );
            Jass::RemoveSound( this.m_sndT1 );
            Jass::RemoveSound( this.m_sndT2 );

            Jass::DestroyGroup( this.m_enumGroup );
            Jass::DestroyTrigger( this.m_spellTrigger );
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

    class SpellD : Spell
    {
        SpellD( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndD1, 100.f, 0.f );
                this.Release( false );
            }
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
                Jass::StopSound( this.m_hero.m_sndQ1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, .3f );
                Jass::SetUnitAnimation( this.m_source, "spell three" );
                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 100.f, 0.f );
            }
            else if ( ticks == 30 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Jass::SetUnitAnimation( this.m_source, "spell four" );
                War3Image::DisplaceLinear( this.m_source, this.m_angle, this.m_distance, .1f, .01f, false, true );

                effect ef = EffectAPI::CreateEx
                (
                    "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl",
                    Jass::MathPointProjectionX( x, this.m_angle, this.m_distance * .5f ),
                    Jass::MathPointProjectionY( y, this.m_angle, this.m_distance * .5f ),
                    .0f,
                    this.m_angle,
                    3.f,
                    1.f
                );
                EffectAPI::SetTimedLife( ef, 3.f );

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                GroupEnumUnitsInLine( this.m_enumGroup, x, y, this.m_angle, this.m_distance, 400.f );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        float u_x = Jass::GetUnitX( u );
                        float u_y = Jass::GetUnitY( u );

                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", u_x, u_y ) );
                        War3Image::DisplaceLinear( u, Jass::MathAngleBetweenPoints( u_x, u_y, this.m_targetX, this.m_targetY ), 200.f, .5f, .01f, false, false );

                        DamageTarget( this.m_source, u, dmg );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellW : Spell
    {
        float m_damage = 0.f;
        int m_slashes = 0;

        SpellW( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                Jass::StopSound( this.m_hero.m_sndW1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                this.m_damage = 5.f * Jass::GetHeroLevel( this.m_source ) + .033f * Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndW1, 100.f, 0.f );
                StunUnit( this.m_source, .3f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "spell two" );
            }
            else
            {
                if ( this.m_slashes < 30 )
                {
                    if ( this.Counter( 0, 2 ) )
                    {
                        float x = Jass::GetUnitX( this.m_source );
                        float y = Jass::GetUnitY( this.m_source );
                        float angle = Jass::GetUnitFacing( this.m_source );
                        bool isEffect = this.Counter( 1, 10 );

                        effect ef = EffectAPI::CreateEx
                        (
                            "Characters\\NanayaShiki\\WEffect.mdl",
                            Jass::MathPointProjectionX( x, angle, 150.f ),
                            Jass::MathPointProjectionY( y, angle, 150.f ),
                            .0f,
                            angle,
                            1.5f,
                            1.f
                        );
                        Jass::SetSpecialEffectAnimation( ef, "stand" );
                        Jass::SetSpecialEffectColour( ef, 0xFF4040FF );
                        EffectAPI::SetTimedLife( ef, 1.f );

                        Jass::GroupEnumUnitsInRange( this.m_enumGroup, Jass::GetSpecialEffectX( ef ), Jass::GetSpecialEffectY( ef ), 350.f, nil );

                        for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                        {
                            if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                            {
                                if ( isEffect )
                                {
                                    Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl", u, "chest" ) );
                                    Jass::IssueImmediateOrder( u, "stop" );
                                }

                                if ( this.m_slashes == 29 )
                                {
                                    Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", u, "chest" ) );
                                }

                                DamageTarget( this.m_source, u, this.m_damage );
                            }
                        }

                        this.m_slashes++;
                    }
                }
                else
                {
                    Jass::SetUnitAnimation( this.m_source, "stand" );
                    this.Release();
                }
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
            if ( this.Stop( 1 ) )
            {
                Jass::StopSound( this.m_hero.m_sndE2, false, false );
                Jass::StopSound( this.m_hero.m_sndE3, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                Sound::PlayWithVolume( this.m_hero.m_sndE3, 100.f, 0.f );
                StunUnit( this.m_source, .9f );
                Jass::SetUnitTimeScale( this.m_source, 2.5f );
                Jass::SetUnitAnimation( this.m_source, "spell channel three" );
                EffectAPI::Dash( this.m_source );
                War3Image::DisplaceLinear( this.m_source, angle, dist + 100.f, .2f, .01f, false, false );
            }
            else if ( ticks == 20 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndE2, 100.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "spell five" );
            }
            else if ( ticks == 70 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 500.f + 75.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndGlass, 60.f, 0.f );
                Jass::SetUnitTimeScale( this.m_source, 1.f );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                War3Image::DisplaceLinear( this.m_source, angle, -300.f, .25f, .01f, false, false );
                StunUnit( this.m_target, 1.f );
                DamageTarget( this.m_source, this.m_target, dmg );

                effect ef;
                ef = EffectAPI::CreateEx( "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl", targX, targY, .0f, angle + 45.f, 2.f, 1.f );
                EffectAPI::SetTimedLife( ef, 4.f );

                ef = EffectAPI::CreateEx( "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl", targX, targY, .0f, angle - 45.f, 2.f, 1.f );
                EffectAPI::SetTimedLife( ef, 4.f );
            }
            else if ( ticks == 95 )
            {
                this.Release();
            }
        }
    }

    class SpellR : Spell
    {
        SpellR( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            int ticks = this.Tick();

            if ( this.Stop( 1 ) && ticks < 160 )
            {
                this.Release();
                return;
            }

            if ( ticks == 0 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                Sound::PlayWithVolume( this.m_hero.m_sndR1, 100.f, 0.f );
                StunUnit( this.m_source, 2.f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "spell channel five" );
                EffectAPI::Dash( this.m_source );
                War3Image::DisplaceLinear( this.m_source, angle, dist - 150.f, .1f, .01f, false, false );
            }
            else if ( ticks == 20 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 325.f + 32.5f * Jass::GetHeroLevel( this.m_source ) + .2f * Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndKick, 60.f, 0.f );
                EffectAPI::PushWind( this.m_source, this.m_target );
                War3Image::DisplaceLinear( this.m_target, angle, 150.f, .2f, .01f, false, false );
                DamageTarget( this.m_source, this.m_target, dmg );
                StunUnit( this.m_target, 1.f );
            }
            else if ( ticks == 40 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                Jass::SetUnitAnimation( this.m_source, "spell channel three" );
                War3Image::DisplaceLinear( this.m_source, angle, dist - 150.f, .1f, .01f, false, false );
            }
            else if ( ticks == 60 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndR2, 100.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "spell channel one" );
            }
            else if ( ticks == 110 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 750.f + 60.f * Jass::GetHeroLevel( this.m_source ) + .25f * Jass::GetHeroInt( this.m_source, true );

                Jass::SetUnitTimeScale( this.m_source, 3.f );
                EffectAPI::PushWind( this.m_source, this.m_target, 50.f, -45.f );
                DamageTarget( this.m_source, this.m_target, dmg );
                Jass::SetUnitFlyHeight( this.m_source, 800.f, 2000.f );
                Jass::SetUnitFlyHeight( this.m_target, 800.f, 2000.f );
                War3Image::DisplaceLinear( this.m_source, angle, 200.f, .4f, .01f, false, false );
                War3Image::DisplaceLinear( this.m_target, angle, 200.f, .4f, .01f, false, false );
            }
            else if ( ticks == 160 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 750.f + 60.f * Jass::GetHeroLevel( this.m_source ) + .25f * Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndR3, 100.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "spell channel four" );
                EffectAPI::PushWind( this.m_source, this.m_target, 700.f, 45.f );

                Jass::SetUnitFlyHeight( this.m_source, 0.f, 3000.f );
                Jass::SetUnitFlyHeight( this.m_target, 0.f, 3000.f );
                War3Image::DisplaceLinear( this.m_source, angle, 200.f, .25f, .01f, false, false );
                War3Image::DisplaceLinear( this.m_target, angle, 200.f, .25f, .01f, false, false );
                DamageTarget( this.m_source, this.m_target, dmg );
            }
            else if ( ticks == 200 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                effect ef;

                for ( int i = 0; i < 4; i++ )
                {
                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\REffect2.mdl", targX, targY, .0f, 270.f, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\NanayaShikiQEffect.mdl", targX, targY, .0f, ( angle + Jass::Pow( -1.f, i ) ) * 30.f, 3.f, .5f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                for ( int i = 0; i < 5; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + .25f * i, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + .25f * i, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                float dmg = 500.f + 40.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, targX, targY, 600.f, nil );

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
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = GetUnitAngle( this.m_source, this.m_target );

                StunUnit( this.m_source, 1.3f );
                Jass::SetUnitAnimation( this.m_source, "spell one" );
                Jass::SetUnitFacing( this.m_source, angle );

                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + .25f * i, 1.f );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }
            }
            else if ( ticks == 90 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );
                float dmg = 3000.f + 300.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                effect ef;

                Sound::PlayWithVolume( this.m_hero.m_sndGlass, 80.f, 0.f );
                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, 0.f );

                War3Image::DisplaceLinear( this.m_source, angle, dist + 250.f, .4f, .01f, false, false );

                for ( int i = 0; i < 17; i++ )
                {
                    if ( i < 3 )
                    {
                        ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\REffect2.mdl", targX, targY, 100.f, 270.f, 4.f, 1.f );
                        EffectAPI::SetTimedLife( ef, 4.f );
                    }

                    if ( i < 8 )
                    {
                        ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + .25f * i, 1.f );
                        Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                        EffectAPI::SetTimedLife( ef, 4.f );
                    }

                    float face = Jass::GetRandomReal( 0.f, 360.f );

                    ef = EffectAPI::CreateEx( "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl", targX, targY, .0f, face, 2.f, .5f );
                    War3Image::DisplaceWithArgs( ef, face, Jass::GetRandomReal( 200.f, 800.f ), .1f, .01f, .0f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                StunUnit( this.m_target, 2.f );
                DamageTarget( this.m_source, this.m_target, dmg );
            }
            else if ( ticks == 130 )
            {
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
