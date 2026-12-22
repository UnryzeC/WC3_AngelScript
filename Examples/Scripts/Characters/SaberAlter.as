#include "Character.as"

namespace SaberAlter
{
    const uint32 UNIT_TYPE_ID = 'H00D';
    const uint32 ITEM_TYPE_ID = 'I01W';
    const uint32 BUFF_TYPE_ID = '0000';
    const string MODEL_PATH = "Characters\\SaberAlter\\SaberAlter";
    const string ICON_PATH = "Characters\\SaberAlter\\ReplaceableTextures\\CommandButtons\\BTNSaberAlterIcon.blp";
    const float SCALE = 2.2f;
    const uint32 D_TYPE_ID = 'A03S';
    const uint32 Q_TYPE_ID = 'A03T';
    const uint32 W_TYPE_ID = 'A03U';
    const uint32 E_TYPE_ID = 'A03V';
    const uint32 R_TYPE_ID = 'A03W';
    const uint32 T_TYPE_ID = 'A03X';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndD1 = nil;
        sound m_sndQ1 = nil;
        sound m_sndQ2 = nil;
        sound m_sndW1 = nil;
        sound m_sndW2 = nil;
        sound m_sndW3 = nil;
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

            string path = "Characters\\SaberAlter\\Sounds\\SaberAlter";
            this.m_sndD1 = Sound::Create( path + "C1.mp3" );
            this.m_sndQ1 = Sound::Create( path + "Q1.mp3" );
            this.m_sndQ2 = Sound::Create( path + "Q2.mp3" );
            this.m_sndW1 = Sound::Create( path + "W1.mp3" );
            this.m_sndW2 = Sound::Create( path + "W2.mp3" );
            this.m_sndW3 = Sound::Create( path + "W3.mp3" );
            this.m_sndE1 = Sound::Create( path + "E1.mp3" );
            this.m_sndE2 = Sound::Create( path + "E2.mp3" );
            this.m_sndR1 = Sound::Create( path + "R1.mp3" );
            this.m_sndR2 = Sound::Create( path + "R2.mp3" );
            this.m_sndT1 = Sound::Create( path + "T1.mp3" );
            this.m_sndT2 = Sound::Create( path + "T2.mp3" );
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
            Jass::RemoveSound( this.m_sndD1 );
            Jass::RemoveSound( this.m_sndQ1 );
            Jass::RemoveSound( this.m_sndQ2 );
            Jass::RemoveSound( this.m_sndW1 );
            Jass::RemoveSound( this.m_sndW2 );
            Jass::RemoveSound( this.m_sndW3 );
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
            if ( this.Stop( 0 ) )
            {
                Jass::StopSound( this.m_hero.m_sndD1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndD1, 100.f, 0.f );
                StunUnit( this.m_source, .2f );
                Jass::SetUnitAnimation( this.m_source, "Morph" );
            }
            else if ( ticks == 20 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\DarkLightningNova.mdl", x, y, 50.f, .0f, .2f * i, .6f + .1f * i );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 300.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        Displacer::Unit::Move( u, GetUnitAngle( this.m_source, u ), 200.f, .5f, .01f, 200.f );
                    }
                }

                this.Release();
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
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 100.f, 0.f );
                StunUnit( this.m_source, .3f );
                Jass::SetUnitTimeScale( this.m_source, 1.5f );
                Jass::SetUnitAnimation( this.m_source, "spell Slam" );
            }
            else if ( ticks == 10 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::MathPointProjectionX( x, this.m_angle, this.m_distance * .5f );
                float targY = Jass::MathPointProjectionY( y, this.m_angle, this.m_distance * .5f );

                War3Image::DisplaceLinear( this.m_source, this.m_angle, this.m_distance, .1f, .01f, false, true );
                Sound::PlayWithVolume( this.m_hero.m_sndQ2, 100.f, 0.f );

                effect ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\SaberAlterClaw.mdl", targX, targY, .0f, this.m_angle, 3.f, .5f );
                Jass::SetSpecialEffectColour( ef, 0xFF800080 );
                EffectAPI::SetTimedLife( ef, 3.f );

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                GroupEnumUnitsInLine( this.m_enumGroup, x, y, this.m_angle, this.m_distance, 400.f );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( u ), Jass::GetUnitY( u ) ) );
                        War3Image::DisplaceLinear( u, this.m_angle, 200.f, .5f, .01f, false, false );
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
                Jass::SetUnitAnimation( this.m_source, "spell Two" );
                EffectAPI::Jump( this.m_source );
                Displacer::Unit::Move( this.m_source, this.m_angle, this.m_distance, .4f, .01f, 200.f + this.m_distance / 5.f );
            }
            else if ( ticks == 40 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                effect ef;

                Sound::PlayWithVolume( this.m_hero.m_sndW2, 100.f, 0.f );
                Sound::PlayWithVolume( this.m_hero.m_sndW3, 100.f, 0.f );

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\LightningStrike1.mdx", x, y ) );
                ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\DarkExplosion.mdl", x, y, .0f, 270.f, .5f, 1.f );

                for ( int i = 0; i < 4; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + .25f * i, 1.f );
                    Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                float dmg = 150.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 300.f, nil );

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

    class SpellE : Spell
    {
        group m_hitGroup = nil;
        float m_move = 0.f;

        SpellE( Hero@ h )
        {
            super( h );
            this.m_hitGroup = Jass::CreateGroup();
        }

        void CleanupGroup()
        {
            if ( this.m_hitGroup != nil )
            {
                Jass::GroupClear( this.m_hitGroup );
                Jass::DestroyGroup( this.m_hitGroup );
                this.m_hitGroup = nil;
            }
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                this.CleanupGroup();
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndE1, 100.f, 0.f );
                StunUnit( this.m_source, .6f );
                Jass::SetUnitAnimation( this.m_source, "spell Five" );
            }
            else if ( ticks == 60 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndE2, 100.f, .5f );
                this.m_sourceX = Jass::GetUnitX( this.m_source );
                this.m_sourceY = Jass::GetUnitY( this.m_source );
            }
            else if ( ticks > 60 )
            {
                this.m_move += 150.f;
                int id = Jass::R2I( this.m_move / 150.f );
                float x = Jass::MathPointProjectionX( this.m_sourceX, this.m_angle, this.m_move );
                float y = Jass::MathPointProjectionY( this.m_sourceY, this.m_angle, this.m_move );

                effect ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\ShadowBurstBigger.mdx", x, y, .0f, .0f, .2f + .05f * id, 1.f );
                EffectAPI::SetTimedLife( ef, 1.f + .025f * id );

                float dmg = 75.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 300.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) && !Jass::IsUnitInGroup( u, this.m_hitGroup ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                        Displacer::Unit::Move( u, .0f, .0f, .5f, .01f, 400.f );

                        Jass::GroupAddUnit( this.m_hitGroup, u );
                    }
                }

                if ( this.m_move >= 1500.f )
                {
                    this.CleanupGroup();
                    this.Release();
                    return;
                }
            }
        }
    }

    class SpellR : Spell
    {
        int m_slashes = 0;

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
                StunUnit( this.m_source, 1.5f );
                Sound::PlayWithVolume( this.m_hero.m_sndR1, 100.f, .0f );
                Sound::PlayWithVolume( this.m_hero.m_sndR2, 100.f, .5f );
            }
            else if ( ticks >= 10 )
            {
                if ( this.Counter( 0, 40 ) )
                {
                    float x = Jass::GetUnitX( this.m_source );
                    float y = Jass::GetUnitY( this.m_source );
                    float angle = Jass::GetUnitFacing( this.m_source );
                    float efX = Jass::MathPointProjectionX( x, angle, 50.f );
                    float efY = Jass::MathPointProjectionY( y, angle, 50.f );

                    Sound::PlayWithVolume( this.m_hero.m_sndR2, 100.f, .5f );
                    Jass::SetUnitAnimation( this.m_source, this.m_slashes == 0 || this.m_slashes == 2 ? "spell Three" : "spell Six" );

                    for ( int i = 0; i < 5; i++ )
                    {
                        effect ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\SaberAlterSlash.mdl", efX, efY, .0f, angle, 1.f, 1.f );
                        EffectAPI::SetTimedLife( ef, 3.f );
                    }

                    War3Image::DisplaceLinear( this.m_source, angle, 100.f, .4f, .01f, false, false );

                    float dmg = 30.f * Jass::GetHeroLevel( this.m_source ) + .25f * Jass::GetHeroInt( this.m_source, true );

                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, efX, efY, 300.f, nil );

                    for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                    {
                        if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                        {
                            DamageTarget( this.m_source, u, dmg );
                            Displacer::Unit::Move( u, angle, this.m_slashes < 3 ? 100.f : 300.f, .35f, .01f, 300.f );
                            Jass::DestroyEffect( Jass::AddSpecialEffectTarget( this.m_slashes < 3 ? "Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl" : "GeneralEffects\\BloodEffect1.mdx", u, "chest" ) );
                        }
                    }

                    this.m_slashes++;

                    if ( this.m_slashes > 3 )
                    {
                        this.Release();
                        return;
                    }
                }
            }
        }
    }

    class SpellT : Spell
    {
        group m_hitGroup = nil;
        float m_moved = 0.f;

        SpellT( Hero@ h )
        {
            super( h );
            this.m_hitGroup = Jass::CreateGroup();
        }

        void CleanupGroup()
        {
            if ( this.m_hitGroup != nil )
            {
                Jass::GroupClear( this.m_hitGroup );
                Jass::DestroyGroup( this.m_hitGroup );
                this.m_hitGroup = nil;
            }
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                this.CleanupGroup();
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, .0f );
                StunUnit( this.m_source, 1.f );
                Jass::SetUnitAnimation( this.m_source, "spell Channel One" );
                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Characters\\SaberAlter\\ShadowBurst.mdx", this.m_source, "weapon" ) );

                EffectAPI::Jump( this.m_source );

                for ( int i = 0; i < 2; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\DarkExplosion.mdl", x, y, .0f, .0f, Jass::GetRandomReal( .95f, 1.25f ), Jass::GetRandomReal( .45f, .7f ) );
                    EffectAPI::SetTimedLife( ef, 2.f );
                }
            }
            else if ( ticks == 100 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Jass::SetUnitAnimation( this.m_source, "spell Channel Two" );
                Sound::PlayWithVolume( this.m_hero.m_sndT2, 100.f, .0f );

                effect ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\DarkWave.mdl", x, y, 50.f, this.m_angle, 1.f, 1.f );
                Jass::SetSpecialEffectColour( ef, 0xFFA0FF70 );
                EffectAPI::SetTimedLife( ef, 3.f );

                this.m_sourceX = x;
                this.m_sourceY = y;
            }

            if ( ticks >= 100 )
            {
                bool isEff = ( this.m_moved % 400.f ) == 0.f;
                this.m_moved += 100.f;

                float efX = Jass::MathPointProjectionX( this.m_sourceX, this.m_angle, this.m_moved );
                float efY = Jass::MathPointProjectionY( this.m_sourceY, this.m_angle, this.m_moved );

                if ( isEff )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\FuzzyStomp.mdl", efX, efY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 3.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );
                }

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", efX, efY ) );

                float dmg = 300.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, efX, efY, 500.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) && !Jass::IsUnitInGroup( u, this.m_hitGroup ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        Jass::GroupAddUnit( this.m_hitGroup, u );
                    }
                }

                if ( this.m_moved >= 3000.f )
                {
                    this.CleanupGroup();
                    this.Release();
                    return;
                }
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
