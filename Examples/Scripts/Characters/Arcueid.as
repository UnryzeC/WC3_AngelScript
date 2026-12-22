#include "Character.as"

namespace Arcueid
{
    const uint32 UNIT_TYPE_ID = 'H00K';
    const uint32 ITEM_TYPE_ID = 'I00E';
    const uint32 BUFF_TYPE_ID = '0000';
    const string MODEL_PATH = "Characters\\Arcueid\\Arcueid";
    const string ICON_PATH = "Characters\\Arcueid\\ReplaceableTextures\\CommandButtons\\BTNArcueidIcon.blp";
    const float SCALE = 2.4f;
    const uint32 D_TYPE_ID = 'A02B';
    const uint32 Q_TYPE_ID = 'A01N';
    const uint32 W_TYPE_ID = 'A01Y';
    const uint32 E_TYPE_ID = 'A026';
    const uint32 R_TYPE_ID = 'A027';
    const uint32 T_TYPE_ID = 'A02A';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndBlood = nil;
        sound m_sndKick = nil;
        sound m_sndSlam = nil;
        sound m_sndQ1 = nil;
        sound m_sndW1 = nil;
        sound m_sndE1 = nil;
        sound m_sndR1 = nil;
        sound m_sndT1 = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            this.m_sndBlood = Sound::Create( "GeneralSounds\\BloodFlow.mp3" );
            this.m_sndKick = Sound::Create( "GeneralSounds\\KickSound1.mp3" );
            this.m_sndSlam = Sound::Create( "GeneralSounds\\SlamSound.mp3" );

            string path = "Characters\\Arcueid\\Sounds\\ArcueidSpell";
            this.m_sndQ1 = Sound::Create( path + "QSound1.mp3" );
            this.m_sndW1 = Sound::Create( path + "WSound1.mp3" );
            this.m_sndE1 = Sound::Create( path + "ESound1.mp3" );
            this.m_sndR1 = Sound::Create( path + "RSound1.mp3" );
            this.m_sndT1 = Sound::Create( path + "TSound1.mp3" );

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
                case Q_TYPE_ID: SpellQ( this ).Start(); break;
                case W_TYPE_ID: SpellW( this ).Start(); break;
                case E_TYPE_ID: SpellE( this ).Start(); break;
                case R_TYPE_ID: SpellR( this ).Start(); break;
                case T_TYPE_ID: SpellT( this ).Start(); break;
            }
        }

        void Destroy()
        {
            Jass::RemoveSound( this.m_sndBlood );
            Jass::RemoveSound( this.m_sndKick );
            Jass::RemoveSound( this.m_sndSlam );
            Jass::RemoveSound( this.m_sndQ1 );
            Jass::RemoveSound( this.m_sndW1 );
            Jass::RemoveSound( this.m_sndE1 );
            Jass::RemoveSound( this.m_sndR1 );
            Jass::RemoveSound( this.m_sndT1 );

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
                StunUnit( this.m_source, .25f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "Spell One" );
            }
            else if ( ticks == 20 )
            {
                float dmg = 250.f + Jass::GetHeroLevel( this.m_source ) * 70.f + Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 100.f, 0.f );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 300.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        float u_x = Jass::GetUnitX( u );
                        float u_y = Jass::GetUnitY( u );
                        float angle = Jass::MathAngleBetweenPoints( this.m_sourceX, this.m_sourceY, u_x, u_y );

                        Displacer::Unit::Move( u, angle, -300.f, .5f, .01f, 250.f );
                        DamageTarget( this.m_source, u, dmg );
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", u_x, u_y ) );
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
                Sound::PlayWithVolume( this.m_hero.m_sndW1, 100.f, 0.f );
                StunUnit( this.m_source, .4f );
                Jass::SetUnitTimeScale( this.m_source, 1.75f );
                Jass::SetUnitAnimation( this.m_source, "Spell Five" );
            }
            else if ( ticks == 10 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, .0f, Jass::GetRandomReal( 1.5f, 2.f ), 1.5f );
                    Jass::SetSpecialEffectAlpha( ef, 0xB9 );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }
            }
            else if ( ticks == 25 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float dmg = 350.f + 60.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 450.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        float targX = Jass::GetUnitX( u );
                        float targY = Jass::GetUnitY( u );
                        float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );

                        War3Image::DisplaceLinear( u, angle, 200.f, .15f, .01f, false, false );
                        DamageTarget( this.m_source, u, dmg );
                    }
                }
            }
            else if ( ticks == 40 )
            {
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
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, .0f, 1.5f, 1.5f );

                EffectAPI::SetTimedLife( ef, 4.f );
                StunUnit( this.m_source, .25f );
                Jass::SetUnitAnimation( this.m_source, "Attack Two" );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BlackBlink.mdx", x, y ) );
            }
            else if ( ticks == 15 )
            {
                Jass::ShowUnit( this.m_source, false );
            }
            else if ( ticks >= 25 )
            {
                float dmg = 100.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndSlam, 60.f, 0.f );
                SetUnitXY( this.m_source, this.m_targetX, this.m_targetY );
                Jass::ShowUnit( this.m_source, true );
                SelectUnit( this.m_source, this.m_owner );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 400.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                    }
                }

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\SlamEffect.mdx", this.m_targetX, this.m_targetY ) );

                for ( int i = 0; i < 3; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", this.m_targetX, this.m_targetY, .0f, .0f, Jass::GetRandomReal( 1.5f, 2.f ), 1.5f );
                    Jass::SetSpecialEffectAlpha( ef, 0xB9 );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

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
            if ( this.Stop( 0 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, .8f );
                Jass::SetUnitTimeScale( this.m_source, 1.75f );
                Jass::SetUnitAnimation( this.m_source, "Attack Slam" );

                DisableTeleport( this.m_target, .8f );
            }
            else if ( ticks == 15 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                float dmg = Jass::GetHeroLevel( this.m_source ) * 150.f + Jass::GetHeroInt( this.m_source, true ) * .5f;

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, angle, 1.5f, 1.5f );
                Jass::SetSpecialEffectAlpha( ef, 0xB9 );
                EffectAPI::SetTimedLife( ef, 4.f );

                Sound::PlayWithVolume( this.m_hero.m_sndKick, 60.f, 0.f );
                DamageTarget( this.m_source, this.m_target, dmg );
                Jass::SetUnitFlyHeight( this.m_target, 600.f, 4000.f );
            }
            else if ( ticks == 25 )
            {
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BlackBlink.mdx", Jass::GetUnitX( this.m_source ), Jass::GetUnitY( this.m_source ) ) );
            }
            else if ( ticks == 30 )
            {
                Jass::SetUnitFlyHeight( this.m_source, 700.f, 4000.f );
                Jass::SetUnitAnimation( this.m_source, "Attack Two" );
            }
            else if ( ticks == 60 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                float dmg = Jass::GetHeroLevel( this.m_source ) * 50.f + Jass::GetHeroInt( this.m_source, true ) * .5f;

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 800.f, angle, 1.5f, 1.5f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                Jass::SetSpecialEffectAlpha( ef, 0xB9 );
                EffectAPI::SetTimedLife( ef, 4.f );

                DamageTarget( this.m_source, this.m_target, dmg );
                Jass::SetUnitFlyHeight( this.m_target, 0.f, 2000.f );
                Jass::SetUnitFlyHeight( this.m_source, 0.f, 99999.f );
                War3Image::DisplaceLinear( this.m_target, angle, 250.f, .2f, .01f, false, false );
            }
            else if ( ticks >= 80 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float dmg = 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                effect ef;

                ef = EffectAPI::CreateEx( "GeneralEffects\\FuzzyStomp.mdl", x, y, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.5f, 1.f );
                EffectAPI::SetTimedLife( ef, 1.f );

                for ( int i = 0; i < 3; i++ )
                {
                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, .0f, Jass::GetRandomReal( 1.5f, 2.f ), 1.5f );
                    Jass::SetSpecialEffectAlpha( ef, 0xB9 );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 400.f, nil );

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
            if ( this.Stop( 0 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, 0.f );
                StunUnit( this.m_source, .5f );
                EffectAPI::SetTimedLife( Jass::AddSpecialEffect( "GeneralEffects\\ValkDust.mdl", Jass::GetUnitX( this.m_source ), Jass::GetUnitY( this.m_source ) ), 4.f );
                Jass::SetUnitAnimation( this.m_source, "Spell Six" );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BlackBlink.mdx", this.m_sourceX, this.m_sourceY ) );
            }
            else if ( ticks == 25 )
            {
                Jass::ShowUnit( this.m_source, false );
                SetUnitXY( this.m_source, this.m_targetX, this.m_targetY );
            }
            else if ( ticks == 45 )
            {
                float dmg = 200.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 600.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        for ( int i = 0; i < 3; i++ )
                        {
                            effect ef = EffectAPI::CreateEx( "GeneralEffects\\ShortSlash\\ShortSlash.mdl", Jass::GetUnitX( u ), Jass::GetUnitY( u ), Jass::GetUnitFlyHeight( u ) + 50.f, i * Jass::GetRandomInt( 60, 90 ), Jass::GetRandomReal( .75f, 1.f ), Jass::GetRandomReal( .75f, 1.f ) );
                            Jass::DestroyEffect( ef );
                        }

                        DamageTarget( this.m_source, u, dmg );
                        Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl", u, "chest" ) );
                        Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl", u, "head" ) );
                    }
                }
            }
            else if ( ticks == 50 )
            {
                Jass::ShowUnit( this.m_source, true );
                Jass::SetUnitAnimation( this.m_source, "Stand" );
                SelectUnit( this.m_source, this.m_owner );

                for ( int i = 0; i < 3; i++ )
                {
                    effect ef = Jass::AddSpecialEffect( "GeneralEffects\\ValkDust.mdl", this.m_targetX, this.m_targetY );
                    Jass::SetSpecialEffectScale( ef, 2.f );
                    Jass::SetSpecialEffectTimeScale( ef, Jass::GetRandomReal( .5f, 2.f ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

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
