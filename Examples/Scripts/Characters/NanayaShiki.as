#include "Character.as"

namespace NanayaShiki
{
    const uint32 UNIT_TYPE_ID = 'H00A';
    const uint32 ITEM_TYPE_ID = 'I006';
    const uint32 BUFF_TYPE_ID = 'B001';
    const string MODEL_PATH = "Characters\\NanayaShiki\\NanayaShiki";
    const string ICON_PATH = "Characters\\NanayaShiki\\ReplaceableTextures\\CommandButtons\\BTNNanayaShikiIcon.blp";
    const float SCALE = 1.4f;
    const uint32 D_TYPE_ID = 'A02P';
    const uint32 Q_TYPE_ID = 'A02M';
    const uint32 W_TYPE_ID = 'A02N';
    const uint32 E_TYPE_ID = 'A02O';
    const uint32 R_TYPE_ID = 'A02Q';
    const uint32 T_TYPE_ID = 'A02R';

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
        sound m_sndE1 = nil;
        sound m_sndE2 = nil;
        sound m_sndR1 = nil;
        sound m_sndR2 = nil;
        sound m_sndT1 = nil;
        sound m_sndT2 = nil;
        sound m_sndT3 = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            this.m_sndKick = Sound::Create( "GeneralSounds\\KickSound1.mp3" );
            this.m_sndGlass = Sound::Create( "GeneralSounds\\GlassShatterSound.mp3" );

            string path = "Characters\\NanayaShiki\\Sounds\\NanayaShikiSpell";
            this.m_sndD1 = Sound::Create( path + "V.mp3" );
            this.m_sndQ1 = Sound::Create( path + "Q.mp3" );
            this.m_sndW1 = Sound::Create( path + "W.wav" );
            this.m_sndE1 = Sound::Create( path + "E1.wav" );
            this.m_sndE2 = Sound::Create( path + "E2.wav" );
            this.m_sndR1 = Sound::Create( path + "R1.mp3" );
            this.m_sndR2 = Sound::Create( path + "R2.wav" );
            this.m_sndT1 = Sound::Create( path + "T1.wav" );
            this.m_sndT2 = Sound::Create( path + "T2.wav" );
            this.m_sndT3 = Sound::Create( path + "T3.mp3" );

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
            Jass::RemoveSound( this.m_sndE1 );
            Jass::RemoveSound( this.m_sndE2 );
            Jass::RemoveSound( this.m_sndR1 );
            Jass::RemoveSound( this.m_sndR2 );
            Jass::RemoveSound( this.m_sndT1 );
            Jass::RemoveSound( this.m_sndT2 );
            Jass::RemoveSound( this.m_sndT3 );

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
                Sound::PlayWithVolume( this.m_hero.m_sndD1, 90.f, 0.f );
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
                Jass::SetUnitAnimation( this.m_source, "spell slam one" );
                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 100.f, 0.f );
            }
            else if ( ticks == 30 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Jass::SetUnitAnimation( this.m_source, "spell throw six" );
                War3Image::DisplaceLinear( this.m_source, this.m_angle, this.m_distance, .1f, .01f, false, true );

                effect ef = EffectAPI::CreateEx
                (
                    "Characters\\NanayaShiki\\NanayaShikiQEffect.mdl",
                    Jass::MathPointProjectionX( x, this.m_angle, this.m_distance * .5f ),
                    Jass::MathPointProjectionY( y, this.m_angle, this.m_distance * .5f ),
                    .0f,
                    this.m_angle,
                    3.f,
                    1.f
                );
                EffectAPI::SetTimedLife( ef, 3.f );

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                bool isEnhanced = Jass::GetUnitBuffLevel( this.m_source, BUFF_TYPE_ID ) > 0;
                if ( isEnhanced )
                {
                    dmg *= 1.5f;
                }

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
                        if ( isEnhanced )
                        {
                            StunUnit( u, 1.f );
                        }
                    }
                }

                Jass::UnitRemoveAbility( this.m_source, BUFF_TYPE_ID );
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
                float dmg = 5.f * Jass::GetHeroLevel( this.m_source ) + .033f * Jass::GetHeroInt( this.m_source, true );
                this.m_damage = Jass::GetUnitBuffLevel( this.m_source, BUFF_TYPE_ID ) == 0 ? dmg : 1.5f * dmg;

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
                        Jass::SetSpecialEffectColour( ef, 0xFFFF00FF );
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
                    Jass::UnitRemoveAbility( this.m_source, BUFF_TYPE_ID );
                    Jass::SetUnitAnimation( this.m_source, "stand" );
                    this.Release();
                }
            }
        }
    }

    class SpellE : Spell
    {
        bool m_isEnhanced = false;

        SpellE( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                this.m_isEnhanced = Jass::GetUnitBuffLevel( this.m_source, BUFF_TYPE_ID ) > 0;
            }

            if ( !this.m_isEnhanced )
            {
                if ( this.Stop( 1 ) )
                {
                    if ( this.Stop( 0 ) )
                    {
                        Jass::StopSound( this.m_hero.m_sndR2, false, false );
                    }

                    this.Release();
                    return;
                }

                if ( ticks == 0 )
                {
                    Sound::PlayWithVolume( this.m_hero.m_sndR2, 90.f, 0.f );
                    StunUnit( this.m_source, .55f );
                    Jass::SetUnitAnimation( this.m_source, "spell slam one" );
                }
                else if ( ticks == 50 )
                {
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dmg = 1000.f + 100.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                    SetUnitXY( this.m_source, Jass::MathPointProjectionX( targX, angle, 100.f ), Jass::MathPointProjectionY( targY, angle, 100.f ) );
                    Jass::SetUnitAnimation( this.m_source, "spell throw six" );
                    DamageTarget( this.m_source, this.m_target, dmg );
                    StunUnit( this.m_target, 2.f );

                    effect ef;
                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\NanayaShikiQEffect.mdl", targX, targY, .0f, angle + 45.f, 2.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\NanayaShikiQEffect.mdl", targX, targY, .0f, angle - 45.f, 2.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", this.m_target, "origin" ) );
                    this.Release();
                }
            }
            else
            {
                if ( ticks < 125 )
                {
                    if ( this.Stop( 1 ) )
                    {
                        if ( this.Stop( 0 ) )
                        {
                            Jass::StopSound( this.m_hero.m_sndR2, false, false );
                        }

                        this.Release();
                        return;
                    }
                }

                if ( ticks == 0 )
                {
                    StunUnit( this.m_source, 1.5f );
                }
                else if ( ticks == 25 )
                {
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dist = GetUnitDistance( this.m_source, this.m_target ) - 150.f;

                    Sound::PlayWithVolume( this.m_hero.m_sndR2, 90.f, 0.f );
                    Jass::SetUnitAnimation( this.m_source, "spell two alternate" );
                    War3Image::DisplaceLinear( this.m_source, angle, dist, .25f, .01f, false, true );
                }
                else if ( ticks == 50 )
                {
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dmg = 1000.f + 100.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                    Sound::PlayWithVolume( this.m_hero.m_sndKick, 60.f, 0.f );
                    Jass::SetUnitAnimation( this.m_source, "spell slam one" );

                    DamageTarget( this.m_source, this.m_target, dmg );
                    Jass::SetUnitFlyHeight( this.m_target, 800.f, 4000.f );
                    War3Image::DisplaceLinear( this.m_target, angle, 300.f, .4f, .01f, false, false, "" );
                }
                else if ( ticks == 75 )
                {
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dist = GetUnitDistance( this.m_source, this.m_target ) - 150.f;

                    Sound::PlayWithVolume( this.m_hero.m_sndE1, 100.f, 0.f );
                    Jass::SetUnitFacing( this.m_source, angle );
                    Jass::SetUnitAnimation( this.m_source, "spell throw three" );
                    Jass::SetUnitFlyHeight( this.m_source, 600.f, 4000.f );
                    SetUnitXY( this.m_source, Jass::MathPointProjectionX( Jass::GetUnitX( this.m_source ), angle, dist ), Jass::MathPointProjectionY( Jass::GetUnitY( this.m_source ), angle, dist ) );
                }
                else if ( ticks == 125 )
                {
                    float x = Jass::GetUnitX( this.m_source );
                    float y = Jass::GetUnitY( this.m_source );
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dmg = 250.f + 25.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );
                    effect ef;

                    Sound::PlayWithVolume( this.m_hero.m_sndE2, 100.f, 0.f );
                    DamageTarget( this.m_source, this.m_target, dmg );

                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 800.f, angle, 1.5f, 3.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "GeneralEffects\\SlamEffect.mdl", x, y, 800.f, angle, 1.5f, 3.f );
                    EffectAPI::SetTimedLife( ef, 3.f );

                    Jass::SetUnitFlyHeight( this.m_target, 0.f, 2000.f );
                    Jass::SetUnitFlyHeight( this.m_source, 0.f, 99999.f );
                    War3Image::DisplaceLinear( this.m_target, angle, 400.f, .4f, .01f, false, false, "" );
                }
                else if ( ticks == 150 )
                {
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );

                    Jass::SetUnitAnimation( this.m_source, "spell throw two" );
                    Jass::UnitRemoveAbility( this.m_source, BUFF_TYPE_ID );

                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\FuzzyStomp.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 3.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );

                    for ( int i = 0; i < 5; i++ )
                    {
                        ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 2.f, Jass::GetRandomReal( .5f, 2.f ) );
                        EffectAPI::SetTimedLife( ef, 4.f );
                    }

                    float dmg = 250.f + 25.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );
                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, targX, targY, 500.f, nil );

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

            if ( this.Stop( 0 ) || ticks == 305 )
            {
                this.Release();
                return;
            }

            if ( ticks == 0 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target ) - 200.f;

                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, 0.f );
                Jass::SetAbilityRemainingCooldown( Jass::GetUnitAbility( this.m_source, D_TYPE_ID ), .01f );
                StunUnit( this.m_source, 3.f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitFacing( this.m_source, angle );
                Jass::SetUnitAnimation( this.m_source, "spell channel one" );
                War3Image::DisplaceLinear( this.m_source, angle, dist, .25f, .01f, false, true );
            }
            else if ( ticks == 25 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = 600.f;

                Jass::SetUnitAnimation( this.m_source, "spell throw four" );
                EffectAPI::InverseDash( this.m_target );

                War3Image::DisplaceLinear( this.m_source, angle, -dist * .5f, 1.f, .01f, false, false );
                War3Image::DisplaceLinear( this.m_target, angle, dist, 1.f, .01f, false, false );
            }
            else if ( ticks == 125 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );
                effect ef;

                Sound::PlayWithVolume( this.m_hero.m_sndT2, 100.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "spell throw five" );

                for ( int i = 0; i < 5; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, Jass::GetRandomReal( .0f, 360.f ), 1.f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0x80, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 50.f, angle, 1.5f, 2.f );
                EffectAPI::SetTimedLife( ef, 4.f );

                ef = EffectAPI::CreateEx( "GeneralEffects\\SlamEffect.mdl", x, y, 50.f, angle, 1.f, 2.f );
                EffectAPI::SetTimedLife( ef, 3.f );

                Jass::SetUnitFacing( this.m_source, angle );
                Displacer::Unit::Move( this.m_source, angle, dist, 1.f, .015f, 400.f );
                string mdl = Jass::GetUnitModel( this.m_source );

                for ( int i = 0; i < 15; i++ )
                {
                    ef = EffectAPI::CreateEx( mdl, x, y, .0f, angle, 1.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );
                    Jass::SetSpecialEffectAnimation( ef, "spell throw five" );
                    Jass::SetSpecialEffectAlpha( ef, 0xFF - 25 * i );
                    War3Image::DisplaceWithArgs( ef, angle, dist, 1.f + .1f * i, .02f, 400.f );
                }
            }
            else if ( ticks == 225 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::GetUnitFacing( this.m_source );
                float dmg = 4000.f + 300.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                effect ef;

                Sound::PlayWithVolume( this.m_hero.m_sndGlass, 80.f, 0.f );
                Sound::PlayWithVolume( this.m_hero.m_sndD1, 100.f, 0.f );

                StunUnit( this.m_target, 1.f );
                DamageTarget( this.m_source, this.m_target, dmg );

                Jass::SetUnitFacing( this.m_source, angle );
                Jass::SetUnitAnimation( this.m_source, "spell throw six" );
                War3Image::DisplaceLinear( this.m_source, angle, 250.f, .8f, .01f, false, false );
                EffectAPI::Dash( this.m_source );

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
            }
        }
    }

    class SpellT : Spell
    {
        effect m_projEffect = nil;

        SpellT( Hero@ h )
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
                StunUnit( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "stand" );
                Jass::SetAbilityRemainingCooldown( Jass::GetUnitAbility( this.m_source, D_TYPE_ID ), .01f );
            }
            else if ( ticks == 50 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndT3, 100.f, 0.f );
                Jass::SetUnitTimeScale( this.m_source, .25f );
                Jass::SetUnitAnimation( this.m_source, "spell one alternate" );
            }
            else if ( ticks == 90 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );

                Jass::SetUnitTimeScale( this.m_source, 1.f );
                Jass::SetUnitAnimation( this.m_source, "attack" );

                this.m_projEffect = EffectAPI::CreateEx
                (
                    "Characters\\NanayaShiki\\REffect.mdl",
                    Jass::MathPointProjectionX( Jass::GetUnitX( this.m_source ), angle, 50.f ),
                    Jass::MathPointProjectionY( Jass::GetUnitY( this.m_source ), angle, 50.f ),
                    100.f,
                    angle,
                    1.f,
                    1.f
                );
                this.m_effects.insertLast( this.m_projEffect );

                this.m_skipTick = true;
                this.m_tick = ticks + 5;
            }
            else if ( ticks == 95 )
            {
                if ( War3Image::DisplaceToTarget( this.m_projEffect, this.m_target, 20.f, 75.f ) )
                {
                    float x = Jass::GetUnitX( this.m_source );
                    float y = Jass::GetUnitY( this.m_source );
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );
                    float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                    string mdl = Jass::GetUnitModel( this.m_source );

                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralSounds\\BlackBlink.mdx", x, y ) );
                    Jass::SetUnitTimeScale( this.m_source, 1.f );
                    Jass::SetUnitFlyHeight( this.m_source, 200.f, 99999.f );
                    Jass::SetUnitAnimation( this.m_source, "spell channel three" );
                    SetUnitXY( this.m_source, targX, targY );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralSounds\\BlackBlink.mdx", targX, targY ) );

                    effect ef = EffectAPI::CreateEx( mdl, Jass::MathPointProjectionX( targX, angle, 150.f ), Jass::MathPointProjectionY( targY, angle, 150.f ), .0f, -angle, 1.f, 1.f );
                    Jass::SetSpecialEffectAlpha( ef, 0xB0 );
                    EffectAPI::SetTimedLife( ef, .8f );
                    Jass::SetSpecialEffectAnimation( ef, "spell slam three" );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralSounds\\BlackBlink.mdx", Jass::GetSpecialEffectX( ef ), Jass::GetSpecialEffectY( ef ) ) );

                    Jass::DestroyEffect( this.m_projEffect );
                    this.m_projEffect = nil;
                    this.m_effects.resize( 0 );

                    this.m_skipTick = false;
                    this.m_tick = ticks + 5;
                    return;
                }
            }
            else if ( ticks == 130 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                effect ef;

                Jass::SetUnitAnimation( this.m_source, "spell throw six" );
                Jass::SetUnitFlyHeight( this.m_source, 0.f, 99999.f );
                War3Image::DisplaceLinear( this.m_source, angle, -300.f, .4f, .01f, false, false );

                for ( int i = 0; i < 3; i++ )
                {
                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\REffect2.mdl", targX, targY, 100.f, 270.f, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\NanayaShikiQEffect.mdl", targX, targY, .0f, angle + 45.f - 45.f * i, 1.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralSounds\\26.mdx", targX, targY ) );
            }
            else if ( ticks == 170 )
            {
                float dmg = 6000.f + 400.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                StunUnit( this.m_target, 2.f );
                DamageTarget( this.m_source, this.m_target, dmg );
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
