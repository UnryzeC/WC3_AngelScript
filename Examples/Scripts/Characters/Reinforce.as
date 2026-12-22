#include "Character.as"

namespace Reinforce
{
    const uint32 UNIT_TYPE_ID = 'H00J';
    const uint32 ITEM_TYPE_ID = 'I010';
    const uint32 BUFF_TYPE_ID = '0000';
    const string MODEL_PATH = "Characters\\Reinforce\\Reinforce";
    const string ICON_PATH = "Characters\\Reinforce\\ReplaceableTextures\\CommandButtons\\BTNReinforceIcon.blp";
    const float SCALE = 2.4f;
    const uint32 D_TYPE_ID = 'A04R';
    const uint32 Q_TYPE_ID = 'A04G';
    const uint32 W_TYPE_ID = 'A04H';
    const uint32 E_TYPE_ID = 'A04I';
    const uint32 R_TYPE_ID = 'A04J';
    const uint32 T_TYPE_ID = 'A04K';

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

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

            string path = "Characters\\Reinforce\\Sounds\\ReinforceSpell";
            this.m_sndQ1 = Sound::Create( path + "QSound1.mp3" );
            this.m_sndW1 = Sound::Create( path + "WSound1.mp3" );
            this.m_sndE1 = Sound::Create( path + "ESound1.mp3" );
            this.m_sndR1 = Sound::Create( path + "CSound1.mp3" );
            this.m_sndR2 = Sound::Create( path + "RSound1.mp3" );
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
                effect ef;

                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 60.f, 0.f );

                ef = EffectAPI::CreateEx( "Characters\\Reinforce\\BlackHole.mdl", this.m_targetX, this.m_targetY, .0f, 270.f, 1.2f, 1.f );
                EffectAPI::SetTimedLife( ef, 1.f );

                ef = EffectAPI::CreateEx( "Characters\\SaberAlter\\DarkExplosion.mdl", this.m_targetX, this.m_targetY, .0f, 270.f, 1.2f, 1.f );
                EffectAPI::SetTimedLife( ef, 3.f );
            }
            else
            {
                if ( ticks <= 100 )
                {
                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 400.f, nil );

                    for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                    {
                        if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                        {
                            float x = Jass::GetUnitX( u );
                            float y = Jass::GetUnitY( u );
                            float angle = Jass::MathAngleBetweenPoints( x, y, this.m_targetX, this.m_targetY ) + 60.f;

                            SetUnitXY( u, Jass::MathPointProjectionX( x, angle, 10.f ), Jass::MathPointProjectionY( y, angle, 10.f ) );
                        }
                    }
                }
                else
                {
                    effect ef;

                    ef = EffectAPI::CreateEx( "GeneralEffects\\SlamEffect.mdl", this.m_targetX, this.m_targetY, 50.f, 270.f, 5.f, 2.f );
                    EffectAPI::SetTimedLife( ef, 3.f );

                    ef = EffectAPI::CreateEx( "Characters\\Reinforce\\firaga6.mdl", this.m_targetX, this.m_targetY, 75.f, 270.f, 4.f, .8f );
                    EffectAPI::SetTimedLife( ef, 3.f );

                    float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 400.f, nil );

                    for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                    {
                        if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                        {
                            float x = Jass::GetUnitX( u );
                            float y = Jass::GetUnitY( u );
                            float angle = Jass::MathAngleBetweenPoints( x, y, this.m_targetX, this.m_targetY );

                            if ( DamageTarget( this.m_source, u, dmg ) )
                            {
                                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", x, y ) );
                                StunUnit( u, 2.f );
                            }

                            Displacer::Unit::Move( u, angle, -200.f, 1, .01f, 0 );
                        }
                    }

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
                Jass::StopSound( this.m_hero.m_sndW1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );

                Sound::PlayWithVolume( this.m_hero.m_sndW1, 60.f, 0.f );

                for ( int i = 0; i < 20; i++ )
                {
                    float face = 36.f * i;
                    float dist = Jass::GetRandomReal( 100.f, 1000.f );
                    float x = Jass::MathPointProjectionX( targX, face, dist );
                    float y = Jass::MathPointProjectionY( targY, face, dist );
                    float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                    float height = Jass::GetRandomReal( 500.f, 1000.f );

                    effect ef;

                    ef = EffectAPI::CreateEx( "Characters\\NanayaShiki\\REffect.mdl", x, y, height, angle, 1.5f, 1.f );
                    Jass::SetSpecialEffectColour( ef, 0xFFFF0000 );
                    Jass::SetSpecialEffectPitch( ef, -45.f );
                    this.m_effects.insertLast( ef );

                    ef = EffectAPI::CreateEx( "Abilities\\Spells\\Orc\\FeralSpirit\\feralspirittarget.mdl", x, y, height, angle, 1.f, 1.f );
                    Jass::SetSpecialEffectColour( ef, 0xFFFF0000 );
                    Jass::DestroyEffect( ef );
                }
            }
            else if ( ticks >= 100 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );

                for ( uint i = 0; i < this.m_effects.length(); i++ )
                {
                    effect ef = this.m_effects[i];
                    Jass::SetSpecialEffectFacing( ef, Jass::MathAngleBetweenPoints( Jass::GetSpecialEffectX( ef ), Jass::GetSpecialEffectY( ef ), targX, targY ) );
                    Jass::SetSpecialEffectX( ef, targX );
                    Jass::SetSpecialEffectY( ef, targY );
                    Jass::SetSpecialEffectHeight( ef, .0f );
                }

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
                StunUnit( this.m_target, 1.f );
                DamageTarget( this.m_source, this.m_target, dmg );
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
                Sound::PlayWithVolume( this.m_hero.m_sndE1, 60.f, 0.f );
            }
            else if ( ticks == 100 )
            {
                effect ef;

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", this.m_targetX, this.m_targetY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "Characters\\Reinforce\\ApocalypseStomp.mdx", this.m_targetX, this.m_targetY ) );

                ef = EffectAPI::CreateEx( "GeneralEffects\\moonwrath.mdl", this.m_targetX, this.m_targetY, 0.f, .0f, 4.f, 1.f );
                Jass::SetSpecialEffectColour( ef, 0xFFFF00FF );
                EffectAPI::SetTimedLife( ef, 4.f );

                ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", this.m_targetX, this.m_targetY, .0f, .0f, 2.5f, .75f );
                EffectAPI::SetTimedLife( ef, 4.f );

                float dmg = 60.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 450.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        if ( DamageTarget( this.m_source, u, dmg ) )
                        {
                            AddBuffTimed( u, 'Bslo', 1.f );
                        }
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
                Jass::StopSound( this.m_hero.m_sndR1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndR1, 60.f, 0.f );
                StunUnit( this.m_source, .25f );
                Jass::SetUnitPathing( this.m_source, false );
                Jass::SetUnitAnimation( this.m_source, "walk" );
            }

            if ( this.Counter( 0, 10 ) )
            {
                StunUnit( this.m_source, .10f );
            }

            float x = Jass::GetUnitX( this.m_source );
            float y = Jass::GetUnitY( this.m_source );
            float targX = Jass::GetUnitX( this.m_target );
            float targY = Jass::GetUnitY( this.m_target );
            float dist = Jass::MathDistanceBetweenPoints( x, y, targX, targY );
            float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
            float moveX = Jass::MathPointProjectionX( x, angle, 20.f );
            float moveY = Jass::MathPointProjectionY( y, angle, 20.f );

            if ( dist > 150.f )
            {
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", x, y ) );
                SetUnitXY( this.m_source, moveX, moveY );
                Jass::SetUnitFacingInstant( this.m_source, angle );
            }
            else
            {
                effect ef;

                ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 50.f, angle, 1.5f, 2.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                EffectAPI::SetTimedLife( ef, 4.f );

                ef = EffectAPI::CreateEx( "GeneralEffects\\SlamEffect.mdl", x, y, 50.f, angle, 1.5f, 2.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                EffectAPI::SetTimedLife( ef, 3.f );

                float dmg = 150.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, Jass::GetUnitX( this.m_target ), Jass::GetUnitY( this.m_target ), 400.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                    }
                }

                Jass::StopSound( this.m_hero.m_sndR1, false, false );
                this.Release();
            }
        }
    }

    class SpellT : Spell
    {
        float m_dispAngle = 800.f;

        SpellT( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, 0.f );
                DisableTeleport( this.m_source, 3.f );
                StunUnit( this.m_source, 3.f );
                Jass::SetUnitAnimation( this.m_source, "spell channel" );
            }

            if ( ticks < 70 )
            {
                if ( Jass::IsUnitDead( this.m_source ) )
                {
                    Jass::StopSound( this.m_hero.m_sndT1, false, false );
                    Jass::SetAbilityRemainingCooldown( Jass::GetUnitAbility( this.m_source, T_TYPE_ID ), .01f );
                    this.Release();
                    return;
                }

                DisplaceCircular( this.m_owner, this.m_targetX, this.m_targetY, 450.f, this.m_dispAngle, 2.5f, "Abilities\\Spells\\Undead\\DeathandDecay\\DeathandDecayTarget.mdl" );
                this.m_dispAngle -= 16.f;
            }
            else if ( ticks == 70 )
            {
                effect ef = EffectAPI::CreateEx( "Characters\\Reinforce\\CosmicField.mdl", this.m_targetX, this.m_targetY, .0f, .0f, 5.f, 1.f );
                this.m_effects.insertLast( ef );

                Jass::SetUnitAnimation( this.m_source, "attack slam" );
            }
            else if ( ticks == 120 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                effect ef;

                Jass::SetUnitAnimation( this.m_source, "spell channel" );

                for ( int i = 1; i < 6; i++ )
                {
                    ef = EffectAPI::CreateEx( "Characters\\Reinforce\\mfqwd.mdl", x, y, .0f, .0f, 1.f * i, .05f * i );
                    Jass::SetSpecialEffectColour( ef, 0xFFFF32FF );
                    EffectAPI::SetTimedLife( ef, 1.8f );
                }

                float targX = Jass::MathPointProjectionX( x, Jass::GetUnitFacing( this.m_source ), 130.f );
                float targY = Jass::MathPointProjectionY( y, Jass::GetUnitFacing( this.m_source ), 130.f );

                ef = EffectAPI::CreateEx( "Characters\\Reinforce\\t_xuliyy.mdl", targX, targY, 30.f, .0f, 1.f, 1.f );
                Jass::SetSpecialEffectColour( ef, 0xFFFF00FF );
                EffectAPI::SetTimedLife( ef, 2.f );
            }
            else if ( ticks == 280 )
            {
                Jass::SetUnitAnimation( this.m_source, "spell slam" );
            }
            else if ( ticks == 300 )
            {
                float dmg = 400.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                effect ef;

                ef = EffectAPI::CreateEx( "Characters\\Reinforce\\ShadowExplosion.mdl", this.m_targetX, this.m_targetY, 50.f, .0f, 10.f, 1.f );
                EffectAPI::SetTimedLife( ef, 4.f );

                ef = EffectAPI::CreateEx( "GeneralEffects\\moonwrath.mdl", this.m_targetX, this.m_targetY, 0.f, .0f, 10.f, 1.f );
                Jass::SetSpecialEffectColour( ef, 0xFFFF00FF );
                EffectAPI::SetTimedLife( ef, 4.f );

                ef = EffectAPI::CreateEx( "GeneralEffects\\apocalypsecowstomp.mdl", this.m_targetX, this.m_targetY, 0.f, .0f, 3.5f, 1.f );
                Jass::SetSpecialEffectColour( ef, 0xFFFF00FF );
                EffectAPI::SetTimedLife( ef, 3.f );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, this.m_targetX, this.m_targetY, 900.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                        War3Image::DisplaceLinear( u, Jass::MathAngleBetweenPoints( this.m_targetX, this.m_targetY, Jass::GetUnitX( u ), Jass::GetUnitY( u ) ), 300.f, 1.f, .01f, false, false );
                    }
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
