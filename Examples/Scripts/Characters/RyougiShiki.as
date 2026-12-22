#include "Character.as"

namespace RyougiShiki
{
    const uint32 UNIT_TYPE_ID = 'H00C';
    const uint32 ITEM_TYPE_ID = 'I01F';
    const uint32 BUFF_TYPE_ID = 'B000';
    const string MODEL_PATH = "Characters\\RyougiShiki\\RyougiShiki";
    const string ICON_PATH = "Characters\\RyougiShiki\\ReplaceableTextures\\CommandButtons\\BTNRyougiShikiIcon.blp";
    const float SCALE = 1.5f;
    const uint32 D_TYPE_ID = 'A035';
    const uint32 Q_TYPE_ID = 'A033';
    const uint32 W_TYPE_ID = 'A032';
    const uint32 E_TYPE_ID = 'A034';
    const uint32 R_TYPE_ID = 'A036';
    const uint32 T_TYPE_ID = 'A037';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndBlood = nil;
        sound m_sndD1 = nil;
        sound m_sndQ1 = nil;
        sound m_sndW1 = nil;
        sound m_sndE1 = nil;
        sound m_sndR1 = nil;
        sound m_sndR2 = nil;
        sound m_sndT1 = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            this.m_sndBlood = Sound::Create( "GeneralSounds\\BloodFlow.mp3" );

            string path = "Characters\\RyougiShiki\\Sounds\\RyougiShikiSpell";
            this.m_sndD1 = Sound::Create( path + "DSound1.mp3" );
            this.m_sndQ1 = Sound::Create( path + "QSound1.mp3" );
            this.m_sndW1 = Sound::Create( path + "WSound1.mp3" );
            this.m_sndE1 = Sound::Create( path + "ESound1.mp3" );
            this.m_sndR1 = Sound::Create( path + "RSound1.mp3" );
            this.m_sndR2 = Sound::Create( path + "RSound2.mp3" );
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
            Jass::RemoveSound( this.m_sndBlood );
            Jass::RemoveSound( this.m_sndD1 );
            Jass::RemoveSound( this.m_sndQ1 );
            Jass::RemoveSound( this.m_sndW1 );
            Jass::RemoveSound( this.m_sndE1 );
            Jass::RemoveSound( this.m_sndR1 );
            Jass::RemoveSound( this.m_sndR2 );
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
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndW1, 100.f, 0.f );
                StunUnit( this.m_source, .2f );
                Jass::SetUnitTimeScale( this.m_source, 1.5f );
                Jass::SetUnitAnimation( this.m_source, "spell channel four" );
            }
            else if ( ticks == 20 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = Jass::GetUnitFacing( this.m_source );
                float targX = Jass::MathPointProjectionX( x, angle, 200.f );
                float targY = Jass::MathPointProjectionY( y, angle, 200.f );

                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 50.f, 0.f );
                Jass::SetUnitTimeScale( this.m_source, 1.f );

                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\RyougiShiki\\RyougiShikiWEffect.mdl", targX, targY, .0f, angle, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                float dmg = 240.f + 80.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, targX, targY, 300.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );

                        Displacer::Unit::Move( u, angle, 300.f, .5f, .01f, 150.f );
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( u ), Jass::GetUnitY( u ) ) );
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
                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 100.f, 0.f );
                StunUnit( this.m_source, .4f );
                Jass::SetUnitAnimation( this.m_source, "Spell Channel Slam" );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                EffectAPI::Dash( this.m_source );

                War3Image::DisplaceLinear( this.m_source, Jass::GetUnitFacing( this.m_source ), this.m_distance, .4f, .01f, false, true );
            }
            else if ( ticks == 40 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = Jass::GetUnitFacing( this.m_source );
                float targX = Jass::MathPointProjectionX( x, angle, 200.f );
                float targY = Jass::MathPointProjectionY( y, angle, 200.f );

                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 50.f, 0.f );
                Jass::SetAbilityRemainingCooldown( Jass::GetUnitAbility( this.m_source, Q_TYPE_ID ), .01f );

                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\RyougiShiki\\RyougiShikiWEffect.mdl", targX, targY, .0f, angle, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 3.f );
                }

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, targX, targY, 400.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( u ), Jass::GetUnitY( u ) ) );
                        War3Image::DisplaceLinear( u, angle, 150.f, .2f, .01f, false, false );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellE : Spell
    {
        float m_midX = 0.f;
        float m_midY = 0.f;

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

                Sound::PlayWithVolume( this.m_hero.m_sndE1, 100.f, 0.f );
                StunUnit( this.m_source, .5f );
                Jass::SetUnitTimeScale( this.m_source, 1.75f );
                Jass::SetUnitAnimation( this.m_source, "spell channel two" );
                War3Image::DisplaceLinear( this.m_source, this.m_angle, this.m_distance, .4f, .01f, false, true );

                this.m_sourceX = x;
                this.m_sourceY = y;
                this.m_midX = Jass::MathPointProjectionX( x, this.m_angle, this.m_distance * .5f );
                this.m_midY = Jass::MathPointProjectionY( y, this.m_angle, this.m_distance * .5f );
            }
            else if ( ticks == 50 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 50.f, 0.f );

                effect ef = EffectAPI::CreateEx( "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl", this.m_midX, this.m_midY, .0f, this.m_angle, 3.f, .5f );
                EffectAPI::SetTimedLife( ef, 3.f );

                float dmg = 75.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                GroupEnumUnitsInLine( this.m_enumGroup, this.m_sourceX, this.m_sourceY, this.m_angle, this.m_distance, 600.f );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( u ), Jass::GetUnitY( u ) ) );
                    }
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
            if ( this.Stop( 1 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, 1.35f );
                Jass::SetUnitAnimation( this.m_source, "spell one" );
                Sound::PlayWithVolume( this.m_hero.m_sndT1, 80.f, 0.f );
            }
            else if ( ticks == 25 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 1000.f + 100.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                Jass::SetUnitAnimation( this.m_source, "spell channel five" );
                DamageTarget( this.m_source, this.m_target, dmg );
                SetUnitXY( this.m_source, Jass::MathPointProjectionX( targX, angle, 100.f ), Jass::MathPointProjectionY( targY, angle, 100.f ) );

                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\RyougiShiki\\RyougiShikiQEffect.mdl", targX, targY, .0f, angle, 2.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 3.f );
                }
            }
            else if ( ticks == 75 )
            {
                Jass::SetUnitAnimation( this.m_source, "spell slam one" );
            }
            else if ( ticks == 135 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float dmg = 1000.f + 100.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 50.f, 0.f );
                DamageTarget( this.m_source, this.m_target, dmg );
                StunUnit( this.m_target, 1.f );

                for ( int i = 0; i < 3; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\REffect2.mdl", targX, targY, 100.f, 270.f, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", targX, targY ) );
                this.Release();
            }
        }
    }

    class SpellT : Spell
    {
        int m_slashes = 0;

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
                StunUnit( this.m_source, 1.25f );
                Jass::SetUnitAnimation( this.m_source, "spell channel three" );
                Sound::PlayWithVolume( this.m_hero.m_sndD1, 100.f, 0.f );
                this.m_skipTick = true;
                this.m_tick = ticks + 1;
            }
            else if ( ticks == 1 )
            {
                if ( War3Image::DisplaceToTarget( this.m_source, this.m_target, 40.f, 600.f ) )
                {
                    float x = Jass::GetUnitX( this.m_source );
                    float y = Jass::GetUnitY( this.m_source );
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );
                    float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                    float dist = Jass::MathDistanceBetweenPoints( x, y, targX, targY );
                    float dmg = 1500.f + 150.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                    Sound::PlayWithVolume( this.m_hero.m_sndR1, 100.f, 0.f );
                    Jass::SetUnitAnimation( this.m_source, "spell channel four" );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );

                    for ( int i = 0; i < 3; i++ )
                    {
                        effect ef = EffectAPI::CreateEx( "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl", targX, targY, .0f, angle, 1.f, 1.f );
                        EffectAPI::SetTimedLife( ef, 4.f );

                        ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + .25f * i, 1.f );
                        Jass::SetSpecialEffectAlpha( ef, Jass::GetRandomInt( 0xA0, 0xC0 ) );
                        EffectAPI::SetTimedLife( ef, 4.f );
                    }

                    War3Image::DisplaceLinear( this.m_source, angle, dist + 250.f, .2f, .01f, false, false );

                    DamageTarget( this.m_source, this.m_target, dmg );
                    StunUnit( this.m_target, .5f );
                    this.m_tick = 5;
                    return;
                }
            }
            else if ( ticks == 5 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );

                if ( this.m_slashes < 30 )
                {
                    Sound::PlayWithVolume( this.m_hero.m_sndR2, 100.f, 0.f );

                    for ( int i = 0; i < 3; i++ )
                    {
                        effect ef = EffectAPI::CreateEx( "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl", targX, targY, .0f, this.m_slashes * 12.f, 1.f, 1.f );
                        EffectAPI::SetTimedLife( ef, 4.f );
                    }

                    this.m_slashes++;
                }
                else
                {
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dist = GetUnitDistance( this.m_source, this.m_target );

                    Jass::SetUnitAnimation( this.m_source, "spell" );
                    Displacer::Unit::Move( this.m_source, angle, dist + 600.f, 1.1f, .01f, 250.f );
                    this.m_tick = 10;
                    this.m_skipTick = false;
                    return;
                }
            }
            else if ( ticks == 70 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                effect ef;
                float dmg = 1500.f + 150.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 70.f, 0.f );

                StunUnit( this.m_target, 1.f );
                DamageTarget( this.m_source, this.m_target, dmg );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", targX, targY ) );

                for ( int i = 0; i < 3; i++ )
                {
                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\REffect2.mdl", targX, targY, 0.f, angle, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "Characters\\ToonoShiki\\TohnoShikiQEffect.mdl", targX, targY, .0f, angle, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }
            }
            else if ( ticks == 120 )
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
