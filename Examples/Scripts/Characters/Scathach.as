#include "Character.as"

namespace Scathach
{
    const uint32 UNIT_TYPE_ID = 'H00H';
    const uint32 ITEM_TYPE_ID = 'I01P';
    const uint32 BUFF_TYPE_ID = '0000';
    const string MODEL_PATH = "Characters\\Scathach\\Scathach";
    const string ICON_PATH = "Characters\\Scathach\\ReplaceableTextures\\CommandButtons\\BTNScathachIcon.blp";
    const float SCALE = 2.4f;
    const uint32 D_TYPE_ID = 'A050';
    const uint32 Q1_TYPE_ID = 'A040';
    const uint32 Q2_TYPE_ID = 'A03Y';
    const uint32 Q3_TYPE_ID = 'A03Z';
    const uint32 W_TYPE_ID = 'A041';
    const uint32 E_TYPE_ID = 'A042';
    const uint32 R_TYPE_ID = 'A043';
    const uint32 T_TYPE_ID = 'A044';

    void SetQState( unit u, int state = 0 )
    {
        Jass::ShowUnitAbility( u, Q1_TYPE_ID, state == 0 );
        Jass::ShowUnitAbility( u, Q2_TYPE_ID, state == 1 );
        Jass::ShowUnitAbility( u, Q3_TYPE_ID, state == 2 );
    }

    void ResetQ( unit u )
    {
        SetQState( u, 0 );
    }

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndGlass = nil;
        sound m_sndQ1 = nil;
        sound m_sndQ2 = nil;
        sound m_sndQ3 = nil;
        sound m_sndW1 = nil;
        sound m_sndE1 = nil;
        sound m_sndR1 = nil;
        sound m_sndR2 = nil;
        sound m_sndT1 = nil;

        Hero( unit u )
        {
            this.m_unit = u;
            this.m_enumGroup = Jass::CreateGroup();

            this.m_sndGlass = Sound::Create( "GeneralSounds\\GlassShatterSound.mp3" );

            string path = "Characters\\Scathach\\Sounds\\ScathachSpell";
            this.m_sndQ1 = Sound::Create( path + "QFirstSound1.mp3" );
            this.m_sndQ2 = Sound::Create( path + "QSecondSound1.mp3" );
            this.m_sndQ3 = Sound::Create( path + "QThirdSound1.mp3" );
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
                case Q1_TYPE_ID: SpellQ1( this ).Start(); break;
                case Q2_TYPE_ID: SpellQ2( this ).Start(); break;
                case Q3_TYPE_ID: SpellQ3( this ).Start(); break;
                case W_TYPE_ID: SpellW( this ).Start(); break;
                case E_TYPE_ID: SpellE( this ).Start(); break;
                case R_TYPE_ID: SpellR( this ).Start(); break;
                case T_TYPE_ID: SpellT( this ).Start(); break;
            }
        }

        void Destroy()
        {
            Jass::RemoveSound( this.m_sndGlass );
            Jass::RemoveSound( this.m_sndQ1 );
            Jass::RemoveSound( this.m_sndQ2 );
            Jass::RemoveSound( this.m_sndQ3 );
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

    class SpellQ1 : Spell
    {
        SpellQ1( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            int ticks = this.Tick();

            if ( this.Stop( 1 ) || ticks == 300 )
            {
                if ( ticks != 300 )
                {
                    Jass::StopSound( this.m_hero.m_sndQ3, false, false );
                }

                ResetQ( this.m_source );
                this.Release();
                return;
            }
            else if ( ticks == 0 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndQ3, 100.f, 0.f );
                StunUnit( this.m_source, .55f );
                Jass::SetUnitFacing( this.m_source, GetUnitAngle( this.m_source, this.m_target ) );
                Jass::SetUnitAnimation( this.m_source, "Attack" );
            }
            else if ( ticks == 20 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                SetQState( this.m_source, Jass::GetUnitLevel( this.m_source ) >= 5 ? 1 : 0 );
                Jass::SetUnitFacing( this.m_source, angle );
                EffectAPI::Dash( this.m_source );
                War3Image::DisplaceLinear( this.m_source, angle, dist - 50.f, .35f, .02f, false, true );
            }
            else if ( ticks == 55 )
            {
                float dmg = 100.f + 50.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                StunUnit( this.m_target, 1.f );
                DamageTarget( this.m_source, this.m_target, dmg );
            }
        }
    }

    class SpellQ2 : Spell
    {
        SpellQ2( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            int ticks = this.Tick();

            if ( this.Stop( 1 ) || ticks == 300 )
            {
                Jass::StopSound( this.m_hero.m_sndQ1, false, false );
                ResetQ( this.m_source );
                this.Release();
                return;
            }
            else if ( ticks == 0 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                Sound::PlayWithVolume( this.m_hero.m_sndQ2, 100.f, 0.f );
                StunUnit( this.m_source, .15f );
                Jass::SetUnitAnimation( this.m_source, "spell Three" );
                War3Image::DisplaceLinear( this.m_source, angle, dist - 150.f, .1f, .02f, false, true );
            }
            else if ( ticks == 10 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 50.f + 25.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                SetQState( this.m_source, Jass::GetUnitLevel( this.m_source ) >= 8 ? 2 : 0 );
                EffectAPI::PushWind( this.m_source, this.m_target );
                War3Image::DisplaceLinear( this.m_target, angle, 200.f, .25f, .01f, false, false );
                DamageTarget( this.m_source, this.m_target, dmg );
                this.Release();
            }
        }
    }

    class SpellQ3 : Spell
    {
        SpellQ3( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 1 ) )
            {
                Jass::StopSound( this.m_hero.m_sndQ1, false, false );
                ResetQ( this.m_source );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 100.f, 0.f );
                StunUnit( this.m_source, .45f );

                Jass::SetUnitFacing( this.m_source, angle );
                Jass::SetUnitAnimation( this.m_source, "Spell Three" );

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, .0f, 2.f, 1.f );
                EffectAPI::SetTimedLife( ef, 4.f );

                War3Image::DisplaceLinear( this.m_source, angle, dist - 150.f, .2f, .02f, false, true );
            }
            else if ( ticks == 20 )
            {
                ResetQ( this.m_source );
                Jass::SetUnitFacing( this.m_source, GetUnitAngle( this.m_source, this.m_target ) );
                Jass::SetUnitAnimation( this.m_source, "Spell Three" );
            }
            else if ( ticks == 45 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 100.f + 25.f * Jass::GetHeroLevel( this.m_source ) + .5f * Jass::GetHeroInt( this.m_source, true );

                Jass::SetUnitFacing( this.m_source, angle );
                EffectAPI::PushWind( this.m_source, this.m_target );
                War3Image::DisplaceLinear( this.m_target, angle, 200.f, .5f, .01f, false, false );
                DamageTarget( this.m_source, this.m_target, dmg );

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
                Jass::StopSound( this.m_hero.m_sndW1, false, false );
                Jass::StopSound( this.m_hero.m_sndQ3, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Sound::PlayWithVolume( this.m_hero.m_sndW1, 100.f, 0.f );
                StunUnit( this.m_source, .5f );
                Jass::SetUnitAnimation( this.m_source, "spell Throw" );

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, .0f, 2.f, 1.f );
                EffectAPI::SetTimedLife( ef, 4.f );

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", x, y ) );
                this.m_effects.insertLast( Jass::AddSpecialEffectTarget( "Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile.mdl", this.m_source, "weapon" ) );

                Displacer::Unit::Move( this.m_source, this.m_angle, this.m_distance, .5f, .01f, 600.f );
            }
            else if ( ticks == 50 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Sound::PlayWithVolume( this.m_hero.m_sndQ3, 100.f, 0.f );

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\LightningStrike1.mdx", x, y ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\SlamEffect.mdx", x, y ) );

                for ( int i = 0; i < 3; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, 0.f, Jass::GetRandomReal( 0.f, 360.f ), 1.5f + .25f * i, Jass::GetRandomReal( .5f, 2.f ) );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 400.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 2.f );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellE : Spell
    {
        float m_knockAngle = 0.f;
        float m_knockDist = 0.f;
        float m_knockSpeed = 0.f;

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
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );

                DisableTeleport( this.m_target, 1.f );
                StunUnit( this.m_source, 1.f );
                Jass::SetUnitPathing( this.m_source, false );
                Jass::SetUnitAnimation( this.m_source, "Spell Three" );

                for ( int i = 0; i < 8; i++ )
                {
                    float dist = 80.f * i;
                    effect ef;

                    ef = EffectAPI::CreateEx( "GeneralEffects\\OrbOfFire.mdl", Jass::MathPointProjectionX( x, angle - 160.f, dist ), Jass::MathPointProjectionY( y, angle - 160.f, dist ), 150.f, angle, 1.5f, 1.f );
                    this.m_effects.insertLast( ef );

                    ef = EffectAPI::CreateEx( "GeneralEffects\\OrbOfFire.mdl", Jass::MathPointProjectionX( x, angle + 160.f, dist ), Jass::MathPointProjectionY( y, angle + 160.f, dist ), 150.f, angle, 1.5f, 1.f );
                    this.m_effects.insertLast( ef );
                }
            }
            else if ( ticks == 50 )
            {
                this.m_tick = ticks + 5;
                this.m_skipTick = true;
            }
            else if ( ticks == 55 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                float dist = Jass::MathDistanceBetweenPoints( x, y, targX, targY );

                if ( this.Counter( 0, 10 ) )
                {
                    StunUnit( this.m_source, .1f );
                }

                if ( dist >= 150.f )
                {
                    Jass::SetUnitFacing( this.m_source, angle );
                    SetUnitXY( this.m_source, Jass::MathPointProjectionX( x, angle, 50.f ), Jass::MathPointProjectionY( y, angle, 50.f ) );
                }
                else
                {
                    Jass::SetUnitAnimation( this.m_source, "spell Seven" );
                    Sound::PlayWithVolume( this.m_hero.m_sndR1, 100.f, 0.f );
                    this.m_skipTick = false;
                }

                for ( uint i = 0; i < this.m_effects.length(); i++ )
                {
                    effect ef = this.m_effects[i];
                    float efAngle = Jass::GetSpecialEffectFacing( ef );

                    Jass::SetSpecialEffectPosition( ef, Jass::MathPointProjectionX( Jass::GetSpecialEffectX( ef ), efAngle, 50.f ), Jass::MathPointProjectionY( Jass::GetSpecialEffectY( ef ), efAngle, 50.f ) );
                }
            }
            else if ( ticks == 60 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );

                Sound::PlayWithVolume( this.m_hero.m_sndR2, 100.f, 0.f );
                Jass::SetUnitFacing( this.m_source, angle );
                Jass::SetUnitAnimation( this.m_source, "spell four" );

                EffectAPI::PushWind( this.m_source, this.m_target );

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\t_huobao.mdl", targX, targY, 100.f, angle, .5f, 1.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );
                EffectAPI::SetTimedLife( ef, 2.f );

                this.m_tick = ticks + 5;
                this.m_skipTick = true;

                this.m_knockAngle = GetUnitAngle( this.m_source, this.m_target );
                this.m_knockDist = 500.f;
                this.m_knockSpeed = this.m_knockDist * .01f / .4f;
            }
            else if ( ticks == 65 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );

                if ( this.Counter( 0, 10 ) )
                {
                    StunUnit( this.m_source, .1f );
                }

                if ( this.m_knockDist >= 0.f )
                {
                    SetUnitXY( this.m_target, Jass::MathPointProjectionX( targX, this.m_knockAngle, this.m_knockSpeed ), Jass::MathPointProjectionY( targY, this.m_knockAngle, this.m_knockSpeed ) );

                    if ( this.Counter( 1, 5 ) )
                    {
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "Abilities\\Weapons\\AncientProtectorMissile\\AncientProtectorMissile.mdl", targX, targY ) );
                    }

                    for ( uint i = 0; i < this.m_effects.length(); i++ )
                    {
                        effect ef = this.m_effects[i];
                        float efAngle = Jass::GetSpecialEffectFacing( ef );

                        Jass::SetSpecialEffectPosition( ef, Jass::MathPointProjectionX( Jass::GetSpecialEffectX( ef ), efAngle, this.m_knockSpeed ), Jass::MathPointProjectionY( Jass::GetSpecialEffectY( ef ), efAngle, this.m_knockSpeed ) );
                    }
                }
                else
                {
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", targX, targY ) );

                    for ( int i = 0; i < 10; i++ )
                    {
                        effect ef = EffectAPI::CreateEx( "GeneralEffects\\t_huobao.mdl", targX, targY, 100.f, 36.f * i, 2.f, 1.f );
                        Jass::SetSpecialEffectPitch( ef, -90.f );
                        EffectAPI::SetTimedLife( ef, 2.f );
                    }

                    float dmg = 75.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, targX, targY, 600.f, nil );

                    for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                    {
                        if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                        {
                            DamageTarget( this.m_source, u, dmg );
                        }
                    }

                    this.Release();
                    return;
                }

                this.m_knockDist -= this.m_knockSpeed;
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
                Jass::StopSound( this.m_hero.m_sndE1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                Sound::PlayWithVolume( this.m_hero.m_sndE1, 80.f, 0.f );
                StunUnit( this.m_source, 1.25f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "spell Three" );
                DisableTeleport( this.m_target, 1.25f );
                War3Image::DisplaceLinear( this.m_source, this.m_angle, GetUnitDistance( this.m_source, this.m_target ) - 100.f, .2f, .01f, false, false );

                for ( int i = 0; i < 3; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, Jass::GetRandomReal( 0.f, 360.f ), .5f * ( i + 1 ), 2.f + .25f * i );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }
            }
            else if ( ticks >= 20 && ticks <= 120 )
            {
                if ( this.Counter( 0, 20 ) )
                {
                    float targX = Jass::GetUnitX( this.m_target );
                    float targY = Jass::GetUnitY( this.m_target );
                    float angle = GetUnitAngle( this.m_source, this.m_target );
                    float dist = GetUnitDistance( this.m_source, this.m_target );
                    float dmg = 25.f * Jass::GetHeroLevel( this.m_source ) + .2f * Jass::GetHeroInt( this.m_source, true );
                    effect ef;

                    Jass::SetUnitAnimationWithRarity( this.m_source, "attack", Jass::RARITY_RARE );
                    Jass::SetUnitFacing( this.m_source, angle );

                    ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", targX, targY, 50.f, angle, 1.5f, 2.f );
                    Jass::SetSpecialEffectPitch( ef, -90.f );
                    EffectAPI::SetTimedLife( ef, 4.f );

                    ef = EffectAPI::CreateEx( "GeneralEffects\\SlamEffect.mdl", targX, targY, 50.f, angle, 1.f, 2.f );
                    Jass::SetSpecialEffectPitch( ef, -90.f );
                    EffectAPI::SetTimedLife( ef, 3.f );

                    War3Image::DisplaceLinear( this.m_target, angle, 50.f, .2f, .01f, false, false );
                    if ( DamageTarget( this.m_source, this.m_target, dmg ) )
                    {
                        if ( ticks <= 100 )
                        {
                            War3Image::DisplaceLinear( this.m_source, angle, dist - 50.f, .2f, .01f, false, false );
                        }
                        else
                        {
                            ef = EffectAPI::CreateEx( "GeneralEffects\\t_huobao.mdl", targX, targY, 100.f, angle, .5f, 1.f );
                            Jass::SetSpecialEffectPitch( ef, -90.f );
                            EffectAPI::SetTimedLife( ef, 2.f );
                            StunUnit( this.m_target, 2.f );
                            this.Release();
                        }
                    }
                }
            }
        }
    }

    class SpellT : Spell
    {
        effect m_spearEffect = nil;
        float m_spearDist = 0.f;

        SpellT( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 0 ) )
            {
                Jass::StopSound( this.m_hero.m_sndQ1, false, false );
                Jass::StopSound( this.m_hero.m_sndT1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float angle = Jass::MathAngleBetweenPoints( x, y, this.m_targetX, this.m_targetY );

                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 100.f, 0.f );
                StunUnit( this.m_source, 1.f );
                Jass::SetUnitAnimation( this.m_source, "spell Three" );

                this.m_spearEffect = EffectAPI::CreateEx( "GeneralEffects\\laxus_lightning_spear.mdl", x, y, 50.f, angle, 2.f, 1.f );
                Jass::SetSpecialEffectColour( this.m_spearEffect, 0x64840000 );
                this.m_effects.insertLast( this.m_spearEffect );
            }
            else if ( ticks < 100 )
            {
                if ( this.Counter( 0, 5 ) )
                {
                    float x = Jass::GetUnitX( this.m_source );
                    float y = Jass::GetUnitY( this.m_source );
                    float angle = Jass::MathAngleBetweenPoints( x, y, this.m_targetX, this.m_targetY );

                    Jass::SetUnitFacing( this.m_source, angle );
                    Jass::SetSpecialEffectFacing( this.m_spearEffect, angle );
                    Jass::SetSpecialEffectScale( this.m_spearEffect, 2.f + ticks / 50.f );
                }
            }
            else if ( ticks == 100 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                this.m_spearDist = Jass::MathDistanceBetweenPoints( x, y, this.m_targetX, this.m_targetY );
                Sound::PlayWithVolume( this.m_hero.m_sndT1, 100.f, 0.f );

                for ( int i = 0; i < 8; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", x, y, .0f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + i / 5.f, 1.25f );
                    Jass::SetSpecialEffectAlpha( ef, 0x50 );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                Jass::SetUnitAnimation( this.m_source, "spell Four" );
            }
            else if ( ticks > 100 )
            {
                float efX = Jass::GetSpecialEffectX( this.m_spearEffect );
                float efY = Jass::GetSpecialEffectY( this.m_spearEffect );
                float angle = Jass::GetSpecialEffectFacing( this.m_spearEffect );
                float moveX = Jass::MathPointProjectionX( efX, angle, 50.f );
                float moveY = Jass::MathPointProjectionY( efY, angle, 50.f );

                if ( this.m_spearDist >= 100.f )
                {
                    Jass::SetSpecialEffectPosition( this.m_spearEffect, moveX, moveY );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", efX, efY ) );

                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, moveX, moveY, 450.f, nil );

                    for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                    {
                        if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                        {
                            float x = Jass::GetUnitX( u );
                            float y = Jass::GetUnitY( u );
                            float toAngle = Jass::MathAngleBetweenPoints( x, y, moveX, moveY );

                            SetUnitXY( u, Jass::MathPointProjectionX( x, toAngle, 50.f ), Jass::MathPointProjectionY( y, toAngle, 50.f ) );
                        }
                    }

                    this.m_spearDist -= 50.f;
                }
                else
                {
                    Sound::PlayWithVolume( this.m_hero.m_sndGlass, 80.f, 0.f );

                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", efX, efY ) );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", efX, efY ) );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\NewDirtEx.mdx", efX, efY ) );

                    for ( int i = 0; i < 8; i++ )
                    {
                        effect ef = EffectAPI::CreateEx( "GeneralEffects\\ValkDust.mdl", efX, efY, .0f, Jass::GetRandomReal( 0.f, 360.f ), 1.f + i / 5.f, 1.25f );
                        Jass::SetSpecialEffectAlpha( ef, 0x50 );
                        EffectAPI::SetTimedLife( ef, 4.f );
                    }

                    float dmg = 300.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                    Jass::GroupEnumUnitsInRange( this.m_enumGroup, efX, efY, 450.f, nil );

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
