#include "Character.as"

namespace KuchikiByakuya
{
    const uint32 UNIT_TYPE_ID = 'H00F';
    const uint32 ITEM_TYPE_ID = 'I016';
    const uint32 BUFF_TYPE_ID = '0000';
    const string MODEL_PATH = "Characters\\KuchikiByakuya\\KuchikiByakuya";
    const string ICON_PATH = "Characters\\KuchikiByakuya\\ReplaceableTextures\\CommandButtons\\BTNKuchikiByakuyaIcon.blp";
    const float SCALE = 2.2f;
    const uint32 D_TYPE_ID = 'A03J';
    const uint32 Q_TYPE_ID = 'A03E';
    const uint32 W_TYPE_ID = 'A03D';
    const uint32 E_TYPE_ID = 'A03G';
    const uint32 R_TYPE_ID = 'A03H';
    const uint32 T_TYPE_ID = 'A03I';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndBlood = nil;
        sound m_sndKick = nil;
        sound m_sndD1 = nil;
        sound m_sndQ1 = nil;
        sound m_sndQ2 = nil;
        sound m_sndW1 = nil;
        sound m_sndE1 = nil;
        sound m_sndR1 = nil;
        sound m_sndR2 = nil;
        sound m_sndT1 = nil;
        sound m_sndT2 = nil;
        sound m_sndT3 = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            this.m_sndBlood = Sound::Create( "GeneralSounds\\BloodFlow.mp3" );
            this.m_sndKick = Sound::Create( "GeneralSounds\\KickSound1.mp3" );

            string path = "Characters\\KuchikiByakuya\\Sounds\\KuchikiByakuyaSpell";
            this.m_sndD1 = Sound::Create( path + "DSound1.mp3" );
            this.m_sndQ1 = Sound::Create( path + "QSound1.mp3" );
            this.m_sndQ2 = Sound::Create( path + "QSound2.mp3" );
            this.m_sndW1 = Sound::Create( path + "WSound1.mp3" );
            this.m_sndE1 = Sound::Create( path + "ESound1.mp3" );
            this.m_sndR1 = Sound::Create( path + "RSound1.mp3" );
            this.m_sndR2 = Sound::Create( path + "RSound2.mp3" );
            this.m_sndT1 = Sound::Create( path + "TSound1.mp3" );
            this.m_sndT2 = Sound::Create( path + "TSound2.mp3" );
            this.m_sndT3 = Sound::Create( path + "TSound3.mp3" );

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
            Jass::RemoveSound( this.m_sndD1 );
            Jass::RemoveSound( this.m_sndQ1 );
            Jass::RemoveSound( this.m_sndQ2 );
            Jass::RemoveSound( this.m_sndW1 );
            Jass::RemoveSound( this.m_sndE1 );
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

    class SpellQ : Spell
    {
        effect m_projEffect = nil;
        group m_hitGroup = nil;

        SpellQ( Hero@ h )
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
                Sound::PlayWithVolume( this.m_hero.m_sndQ2, 90.f, 0.f );
                StunUnit( this.m_source, .25f );
                Jass::SetUnitAnimation( this.m_source, "spell" );
            }
            else if ( ticks == 25 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = Jass::GetUnitFacing( this.m_source );

                this.m_projEffect = EffectAPI::CreateEx
                (
                    "Characters\\KuchikiByakuya\\KuchikiByakuyaSpellQEffect.mdl",
                    Jass::MathPointProjectionX( x, angle, 150.f ),
                    Jass::MathPointProjectionY( y, angle, 150.f ),
                    .0f,
                    angle,
                    1.5f,
                    1.f
                );

                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 90.f, 0.f );
                this.m_effects.insertLast( this.m_projEffect );
                War3Image::DisplaceLinear( this.m_projEffect, angle, 1250.f, .5f, .01f, false, false, "" );
            }

            if ( ticks >= 25 && this.m_projEffect != nil )
            {
                float x = Jass::GetSpecialEffectX( this.m_projEffect );
                float y = Jass::GetSpecialEffectY( this.m_projEffect );
                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 250.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) && !Jass::IsUnitInGroup( u, this.m_hitGroup ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        Jass::GroupAddUnit( this.m_hitGroup, u );
                    }
                }

                if ( ticks == 60 )
                {
                    this.CleanupGroup();
                    this.Release();
                }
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
            if ( this.Stop( 1 ) )
            {
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndW1, 100.f, 0.f );
                StunUnit( this.m_source, .25f );
                Jass::SetUnitAnimation( this.m_source, "spell channel one" );
            }
            else if ( ticks >= 10 && ticks <= 20 )
            {
                if ( this.Counter( 0, 2 ) )
                {
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );
                    int count = int( this.m_effects.length() );
                    float efAngle = 60.f * count;
                    float efX = Jass::MathPointProjectionX( targX, efAngle, 100.f );
                    float efY = Jass::MathPointProjectionY( targY, efAngle, 100.f );

                    effect ef = EffectAPI::CreateEx( "Characters\\KuchikiByakuya\\KuchikiByakuyaSenkeiSword.mdl", efX, efY, 350.f, .0f, 3.f, 1.f );
                    Jass::SetSpecialEffectAnimation( ef, "stand" );
                    Jass::SetSpecialEffectPitch( ef, -85.f );
                    EffectAPI::SetTimedLife( ef, .25f - count * .01f );

                    this.m_effects.insertLast( ef );
                }
            }
            else if ( ticks == 50 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                uint count = this.m_effects.length();

                if ( count > 0 )
                {
                    float angleStep = 360.f / count;

                    for ( uint i = 0; i < count; i++ )
                    {
                        effect ef = this.m_effects[i];
                        Jass::SetSpecialEffectPosition( ef, Jass::MathPointProjectionX( targX, i * angleStep, 100.f ), Jass::MathPointProjectionY( targY, i * angleStep, 100.f ) );
                        Jass::SetSpecialEffectHeight( ef, 100.f );
                    }
                }

                // Clear array without destroying timed-life sword effects early
                this.m_effects.resize( 0 );

                float dmg = 245.f + 65.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                DamageTarget( this.m_source, this.m_target, dmg );
                StunUnit( this.m_source, 1.f );

                effect ef = EffectAPI::CreateEx( "Characters\\KuchikiByakuya\\KuchikiByakuyaSpellQEffect.mdl", targX, targY, .0f, .0f, 1.5f, 1.f );
                EffectAPI::SetTimedLife( ef, .5f );

                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", this.m_target, "origin" ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\Spark_Pink.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\Deadspirit Asuna.mdx", targX, targY ) );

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
                Sound::PlayWithVolume( this.m_hero.m_sndE1, 90.f, 0.f );
                StunUnit( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "spell Slam" );
            }
            else if ( ticks == 10 )
            {
                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\plasma.mdl", this.m_targetX, this.m_targetY, .0f, .0f, 1.3f + i * .1f, 1.f );
                    Jass::SetSpecialEffectAnimation( ef, "stand" );
                    Jass::SetSpecialEffectColour( ef, 0xFFFF3060 );
                    EffectAPI::SetTimedLife( ef, 2.f );
                }
            }
            else if ( ticks >= 20 && ticks <= 200 )
            {
                if ( this.Counter( 0, 20 ) )
                {
                    float dmg = 3.f * Jass::GetHeroLevel( this.m_source ) + .05f * Jass::GetHeroInt( this.m_source, true );
                    float dmgFin = 40.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 450.f, nil );

                    for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                    {
                        if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                        {
                            if ( ticks != 200 )
                            {
                                DamageTarget( this.m_source, u, dmg );
                                AddBuffTimed( u, 'Bslo', 1.f, false );
                            }
                            else
                            {
                                DamageTarget( this.m_source, u, dmgFin );
                                StunUnit( u, 1.f );
                                War3Image::DisplaceLinear( u, Jass::MathAngleBetweenPoints( this.m_targetX, this.m_targetY, Jass::GetUnitX( u ), Jass::GetUnitY( u ) ), 300.f, .5f, .01f, false, false );
                            }

                            Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl", u, "chest" ) );
                        }
                    }

                    if ( ticks == 200 )
                    {
                        effect ef = EffectAPI::CreateEx( "Characters\\KuchikiByakuya\\KuchikiByakuyaSakuraExplosionEffect.mdl", this.m_targetX, this.m_targetY, 50.f, .0f, 1.f, .3f );
                        EffectAPI::SetTimedLife( ef, 5.f );

                        this.Release();
                    }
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

            if ( this.Stop( 0 ) || ticks > 1000 )
            {
                this.Release();
                return;
            }

            if ( ticks == 0 )
            {
                Jass::SetUnitAnimation( this.m_source, "morph" );
            }
            else if ( ticks == 25 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                for ( int i = 0; i < 3; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "Characters\\KuchikiByakuya\\KuchikiByakuyaBankaiEffect.mdl", x, y, 200.f * i, .0f, 1.f, 3.f );
                    Jass::SetSpecialEffectTimeScale( ef, 3.f );
                    this.m_effects.insertLast( ef );
                }
            }
            else if ( ticks >= 100 )
            {
                float x = .0f;
                float y = .0f;

                for ( uint i = 0; i < this.m_effects.length(); i++ )
                {
                    effect ef = this.m_effects[i];
                    float newFacing = 0.f;

                    if ( i == 0 )
                    {
                        newFacing = 5.f;
                        x = Jass::GetSpecialEffectX( ef );
                        y = Jass::GetSpecialEffectY( ef );
                    }
                    else if ( i == 1 )
                    {
                        newFacing = -5.f;
                    }
                    else if ( i == 2 )
                    {
                        newFacing = 7.5f;
                    }

                    Jass::SetSpecialEffectFacing( ef, Jass::GetSpecialEffectFacing( ef ) + newFacing );
                }

                if ( this.Counter( 0, 25 ) )
                {
                    float dmg = 5.f * Jass::GetHeroLevel( this.m_source ) + .05f * Jass::GetHeroInt( this.m_source, true );
                    bool isEffect = this.Counter( 1, 5 );

                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 800.f, nil );

                    for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                    {
                        if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                        {
                            DamageTarget( this.m_source, u, dmg );

                            if ( isEffect )
                            {
                                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl", u, "chest" ) );
                                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl", u, "head" ) );
                            }
                        }
                    }
                }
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
                Sound::PlayWithVolume( this.m_hero.m_sndT3, 100.f, 0.f );
                StunUnit( this.m_source, 2.5f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "Attack Alternate One" );
            }
            else if ( ticks == 40 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );

                Sound::PlayWithVolume( this.m_hero.m_sndKick, 60.f, 0.f );
                EffectAPI::PushWind( this.m_source, this.m_target );

                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\QQQQQ.mdx", this.m_target, "chest" ) );
                StunUnit( this.m_target, 2.f );

                War3Image::DisplaceLinear( this.m_target, angle, 400.f, .4f, .01f, false, false );
            }
            else if ( ticks == 80 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndT2, 100.f, 0.f );
                Jass::SetUnitTimeScale( this.m_source, 1.f );
                Jass::SetUnitAnimation( this.m_source, "spell three" );
            }
            else if ( ticks == 120 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                Jass::SetUnitAnimation( this.m_source, "spell four" );
                EffectAPI::Dash( this.m_source );

                War3Image::DisplaceLinear( this.m_source, angle, dist - 250.f, .5f, .01f, false, false );
            }
            else if ( ticks == 170 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, 0.f );
                Jass::SetUnitAnimation( this.m_source, "spell one" );
                EffectAPI::Dash( this.m_source );
            }
            else if ( ticks == 180 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );
                effect ef;

                for ( int i = 0; i < 2; i++ )
                {
                    ef = EffectAPI::CreateEx( "Characters\\RyougiShiki\\RyougiShikiQEffect.mdl", targX, targY, .0f, angle, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 3.f );
                }

                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\QQQQQ.mdx", this.m_target, "chest" ) );

                ef = EffectAPI::CreateEx( "GeneralEffects\\qianbenying8.mdl", targX, targY, .0f, .0f, 1.f, 1.f );
                EffectAPI::SetTimedLife( ef, .5f );

                War3Image::DisplaceLinear( this.m_source, angle, dist + 400.f, .6f, .01f, false, false );
            }
            else if ( ticks == 250 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                effect ef;
                float dmg = 3000.f + 300.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 60.f, 0.f );

                for ( int i = 0; i < 5; i++ )
                {
                    ef = EffectAPI::CreateEx( "Characters\\KuchikiByakuya\\KuchikiByakuyaSakuraExplosionEffect.mdl", targX, targY, 50.f, .0f, .5f * i, .3f + i );
                    EffectAPI::SetTimedLife( ef, 5.f );
                }

                ef = EffectAPI::CreateEx( "GeneralEffects\\qianbenying8.mdl", targX, targY, .0f, .0f, 1.f, 1.f );
                EffectAPI::SetTimedLife( ef, .5f );

                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", this.m_target, "chest" ) );
                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", this.m_target, "origin" ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\Spark_Pink.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\Deadspirit Asuna.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", targX, targY ) );

                StunUnit( this.m_target, 1.f );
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
