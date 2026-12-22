#include "Character.as"

namespace Akame
{
    const uint32 UNIT_TYPE_ID = 'H00G';
    const uint32 ITEM_TYPE_ID = 'I01V';
    const uint32 BUFF_TYPE_ID = 'B006';
    const string MODEL_PATH = "Characters\\Akame\\Akame";
    const string ICON_PATH = "Characters\\Akame\\ReplaceableTextures\\CommandButtons\\BTNAkameIcon.blp";
    const float SCALE = 1.5f;
    const uint32 D1_TYPE_ID = 'A03K';
    const uint32 D2_TYPE_ID = 'A052';
    const uint32 Q_TYPE_ID = 'A03L';
    const uint32 W_TYPE_ID = 'A03M';
    const uint32 E_TYPE_ID = 'A03N';
    const uint32 R_TYPE_ID = 'A03O';
    const uint32 T_TYPE_ID = 'A03P';

    class PoisonEffect : SpellInstance
    {
        uint32 m_buffId = BUFF_TYPE_ID;

        PoisonEffect( unit source, unit target, uint32 buffId = BUFF_TYPE_ID )
        {
            super( nil, source, target, 0.f, 0.f );
            this.m_buffId = buffId;
        }

        void OnTick() override
        {
            if ( this.m_source == nil || this.m_target == nil )
            {
                this.Release( false );
                return;
            }

            if ( Jass::GetUnitAbilityLevel( this.m_target, this.m_buffId ) > 0 )
            {
                float dmg = 10.f + Jass::GetHeroLevel( this.m_source ) + .1f * Jass::GetHeroInt( this.m_source, true );
                DamageTarget( this.m_source, this.m_target, dmg );
            }
            else
            {
                this.Release( false );
            }
        }
    }

    void PoisonCheck( unit source, unit targ, uint32 buffId = BUFF_TYPE_ID )
    {
        PoisonEffect( source, targ, buffId ).Start( 1.f, true );
    }

    class Hero
    {
        unit m_unit = nil;
        trigger m_spellTrigger = nil;
        group m_enumGroup = nil;

        sound m_sndBlood = nil;
        sound m_sndKick = nil;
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
            this.m_sndKick = Sound::Create( "GeneralSounds\\KickSound1.mp3" );

            string path = "Characters\\Akame\\Sounds\\AkameSpell";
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
                case D1_TYPE_ID:
                case D2_TYPE_ID: SpellD( this ).Start(); break;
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
        float m_dashDist = -400.f;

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
                if ( this.m_abilityTypeId == D2_TYPE_ID )
                {
                    this.m_dashDist = -350.f;
                    Jass::ShowUnitAbility( this.m_source, Q_TYPE_ID, true );
                    Jass::ShowUnitAbility( this.m_source, D2_TYPE_ID, false );
                }

                Sound::PlayWithVolume( this.m_hero.m_sndD1, 80.f, 0.f );
                StunUnit( this.m_source, .3f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "spell two" );
                Jass::SetUnitInvulnerable( this.m_source, true );
            }
            else if ( ticks == 20 )
            {
                Displacer::Unit::Move( this.m_source, this.m_angle, this.m_dashDist, .2f, .01f, 0 );
            }
            else if ( ticks == 30 )
            {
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
            int ticks = this.Tick();

            if ( this.Stop( 0 ) || ticks == 200 )
            {
                if ( ticks != 200 )
                {
                    Jass::StopSound( this.m_hero.m_sndQ1, false, false );
                }

                Jass::ShowUnitAbility( this.m_source, Q_TYPE_ID, true );
                Jass::ShowUnitAbility( this.m_source, D2_TYPE_ID, false );
                this.Release();
                return;
            }
            else if ( ticks == 0 )
            {
                StunUnit( this.m_source, .2f );
                Jass::SetUnitAnimation( this.m_source, "Spell Four" );
            }
            else if ( ticks == 20 )
            {
                float angle = Jass::GetUnitFacing( this.m_source );
                float dist = 200.f;
                float x = Jass::MathPointProjectionX( Jass::GetUnitX( this.m_source ), angle, dist );
                float y = Jass::MathPointProjectionY( Jass::GetUnitY( this.m_source ), angle, dist );

                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 60.f, 0.f );

                Jass::ShowUnitAbility( this.m_source, Q_TYPE_ID, false );
                Jass::ShowUnitAbility( this.m_source, D2_TYPE_ID, true );

                for ( int i = 0; i < 5; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\AkihaClaw.mdl", x, y, .0f, angle + 30.f, 1.5f, .8f );
                    EffectAPI::SetTimedLife( ef, 4.f );
                }

                float dmg = 250.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                Jass::GroupEnumUnitsInRange( this.m_enumGroup, x, y, 400.f, nil );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( u ), Jass::GetUnitY( u ) ) );
                        DamageTarget( this.m_source, u, dmg );
                        StunUnit( u, 1.f );
                    }
                }
            }
        }
    }

    class SpellW : Spell
    {
        int m_alpha = 0xFF;

        SpellW( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 1 ) )
            {
                if ( this.Stop( 0 ) )
                {
                    Jass::StopSound( this.m_hero.m_sndW1, false, false );
                }

                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, .2f );
                Jass::SetUnitPathing( this.m_source, false );
                Jass::SetUnitAnimation( this.m_source, "Spell Channel" );
                this.m_effects.insertLast( Jass::AddSpecialEffectTarget( "Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile.mdl", this.m_source, "weapon" ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BlackBlink.mdx", Jass::GetUnitX( this.m_source ), Jass::GetUnitY( this.m_source ) ) );
            }
            else
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );

                this.m_alpha = Jass::MathIntegerClamp( this.m_alpha - 5, 0, 0xFF );
                Jass::SetUnitVertexColor( this.m_source, 0xFF, 0xFF, 0xFF, this.m_alpha );

                if ( War3Image::DisplaceToTarget( this.m_source, this.m_target, 20.f, 100.f ) )
                {
                    float dmg = 200.f + 100.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                    Sound::PlayWithVolume( this.m_hero.m_sndW1, 100.f, 0.f );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );

                    for ( int i = 0; i < 5; i++ )
                    {
                        effect ef = EffectAPI::CreateEx( "Characters\\RyougiShiki\\RyougiShikiWEffect.mdl", x, y, .0f, angle, 4.f, 1.f );
                        //Jass::SetSpecialEffectColour( ef, 0xFFFF7000 );
                        EffectAPI::SetTimedLife( ef, 3.f );
                    }

                    StunUnit( this.m_target, 1.f );
                    DamageTarget( this.m_source, this.m_target, dmg );
                    Jass::SetUnitAnimation( this.m_source, "attack" );

                    this.Release();
                    return;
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
            if ( this.Stop( 0 ) )
            {
                Jass::StopSound( this.m_hero.m_sndE1, false, false );
                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                StunUnit( this.m_source, .3f );
                Jass::SetUnitAnimation( this.m_source, "Spell Four" );
                Sound::PlayWithVolume( this.m_hero.m_sndE1, 100.f, 0.f );
            }
            else if ( ticks == 30 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\AkihaClaw.mdl", Jass::MathPointProjectionX( x, this.m_angle, this.m_distance * .5f ), Jass::MathPointProjectionY( y, this.m_angle, this.m_distance * .5f ), .0f, this.m_angle, 3.f, 1.f );
                EffectAPI::SetTimedLife( ef, 3.f );

                War3Image::DisplaceLinear( this.m_source, this.m_angle, this.m_distance, .1f, .01f, false, true );

                float dmg = 300.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );
                GroupEnumUnitsInLine( this.m_enumGroup, x, y, this.m_angle, this.m_distance, 450.f );

                for ( unit u = Jass::GroupForEachUnit( this.m_enumGroup ); u != nil; u = Jass::GroupForEachUnit( this.m_enumGroup ) )
                {
                    if ( Jass::IsUnitAlive( u ) && Jass::IsUnitEnemy( u, this.m_owner ) )
                    {
                        DamageTarget( this.m_source, u, dmg );
                        War3Image::DisplaceLinear( u, this.m_angle, 200.f, .5f, .01f, false, false );
                        Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( u ), Jass::GetUnitY( u ) ) );
                    }
                }

                this.Release();
            }
        }
    }

    class SpellR : Spell
    {
        int m_slashCount = 0;

        SpellR( Hero@ h )
        {
            super( h );
        }

        void OnTick() override
        {
            if ( this.Stop( 1 ) )
            {
                if ( this.Stop( 0 ) )
                {
                    Jass::StopSound( this.m_hero.m_sndBlood, false, false );
                    Jass::StopSound( this.m_hero.m_sndKick, false, false );
                    Jass::StopSound( this.m_hero.m_sndD1, false, false );
                    Jass::StopSound( this.m_hero.m_sndW1, false, false );
                    Jass::StopSound( this.m_hero.m_sndR1, false, false );
                    Jass::StopSound( this.m_hero.m_sndR2, false, false );
                }

                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                War3Image::DisplaceLinear( this.m_source, angle, dist - 150.f, .6f, .01f, false, false );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
                StunUnit( this.m_source, 2.8f );
                Jass::SetUnitAnimation( this.m_source, "spell three" );
            }
            else if ( ticks == 40 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 250.f + 30.f * Jass::GetHeroLevel( this.m_source );

                Sound::PlayWithVolume( this.m_hero.m_sndKick, 60.f, 0.f );
                Sound::PlayWithVolume( this.m_hero.m_sndD1, 80.f, 0.f );

                EffectAPI::PushWind( this.m_source, this.m_target );

                War3Image::DisplaceLinear( this.m_target, angle, 400.f, .5f, .01f, false, false );
                DamageTarget( this.m_source, this.m_target, dmg );
                Jass::SetUnitAnimation( this.m_source, "spell two" );
                Displacer::Unit::Move( this.m_source, angle, -400.f, 1, .01f, 0 );
            }
            else if ( ticks == 140 )
            {
                Sound::PlayWithVolume( this.m_hero.m_sndR2, 80.f, 0.f );

                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BlackBlink.mdx", Jass::GetUnitX( this.m_source ), Jass::GetUnitY( this.m_source ) ) );
                Jass::ShowUnit( this.m_source, false );
                this.m_skipTick = true;
                this.m_tick = ticks + 5;
            }
            else if ( ticks == 145 )
            {
                float dmg = 25.f + Jass::GetHeroLevel( this.m_source );

                if ( this.m_slashCount < 20 )
                {
                    float angle = this.m_slashCount * 18.f;
                    float efX = Jass::MathPointProjectionX( Jass::GetUnitX( this.m_target ), angle, 150.f );
                    float efY = Jass::MathPointProjectionY( Jass::GetUnitY( this.m_target ), angle, 150.f );
                    effect ef;

                    DamageTarget( this.m_source, this.m_target, dmg );

                    if ( this.Counter( 0, 4 ) )
                    {
                        ef = Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", this.m_target, "chest" );
                        Jass::SetSpecialEffectScale( ef, .5f );
                        Jass::DestroyEffect( ef );
                    }

                    ef = EffectAPI::CreateEx( "GeneralEffects\\BlackBlink.mdx", efX, efY, .0f, .0f, .75f, 1.f );
                    Jass::DestroyEffect( ef );

                    this.m_slashCount++;
                }
                else
                {
                    this.m_skipTick = false;
                    this.m_tick = ticks + 1;
                    Jass::ShowUnit( this.m_source, true );
                    SelectUnit( this.m_source, this.m_owner );
                    Jass::SetUnitFacing( this.m_source, GetUnitAngle( this.m_source, this.m_target ) );
                    Jass::SetUnitTimeScale( this.m_source, .1f );
                    Jass::SetUnitAnimation( this.m_source, "attack" );
                    Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BlackBlink.mdx", Jass::GetUnitX( this.m_source ), Jass::GetUnitY( this.m_source ) ) );
                    this.m_effects.insertLast( Jass::AddSpecialEffectTarget( "Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile.mdl", this.m_source, "weapon" ) );
                    return;
                }
            }
            else if ( ticks == 190 )
            {
                SelectUnit( this.m_source, this.m_owner );
                Sound::PlayWithVolume( this.m_hero.m_sndW1, 90.f, 0.f );
                Jass::SetUnitTimeScale( this.m_source, 2.f );
            }
            else if ( ticks == 210 )
            {
                float x = Jass::GetUnitX( this.m_source );
                float y = Jass::GetUnitY( this.m_source );
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = Jass::MathAngleBetweenPoints( x, y, targX, targY );
                float dist = Jass::MathDistanceBetweenPoints( x, y, targX, targY );

                Sound::PlayWithVolume( this.m_hero.m_sndR1, 90.f, 0.f );

                for ( int i = 0; i < 3; i++ )
                {
                    effect ef = EffectAPI::CreateEx( "GeneralEffects\\AkihaClaw.mdl", targX, targY, .0f, angle, 4.f, 1.f );
                    EffectAPI::SetTimedLife( ef, 1.f );
                }

                War3Image::DisplaceLinear( this.m_source, angle, dist + 400.f, .2f, .01f, false, false );
                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", this.m_target, "origin" ) );
            }
            else if ( ticks == 250 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float dmg = 500.f + 50.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                StunUnit( this.m_target, 1.f );
                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 60.f, 0.f );
                DamageTarget( this.m_source, this.m_target, dmg );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", targX, targY ) );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", targX, targY ) );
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
                Jass::StopSound( this.m_hero.m_sndKick, false, false );
                Jass::StopSound( this.m_hero.m_sndQ1, false, false );
                Jass::StopSound( this.m_hero.m_sndT1, false, false );

                this.Release();
                return;
            }

            int ticks = this.Tick();

            if ( ticks == 0 )
            {
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dist = GetUnitDistance( this.m_source, this.m_target );

                War3Image::DisplaceLinear( this.m_source, angle, dist - 150.f, .5f, .01f, false, false );
                StunUnit( this.m_source, 2.f );
                Jass::SetUnitAnimation( this.m_source, "spell three" );
                StunUnit( this.m_target, 2.f );
                this.m_effects.insertLast( Jass::AddSpecialEffectTarget( "Abilities\\Weapons\\PhoenixMissile\\Phoenix_Missile.mdl", this.m_source, "weapon" ) );
            }
            else if ( ticks == 50 )
            {
                float targX = Jass::GetUnitX( this.m_target );
                float targY = Jass::GetUnitY( this.m_target );
                float angle = GetUnitAngle( this.m_source, this.m_target );
                float dmg = 500.f + 50.f * Jass::GetHeroLevel( this.m_source );

                Sound::PlayWithVolume( this.m_hero.m_sndKick, 60.f, 0.f );
                EffectAPI::PushWind( this.m_source, this.m_target );

                effect ef = EffectAPI::CreateEx( "GeneralEffects\\wave.mdl", targX, targY, 200.f, angle, 1.f, 1.f );
                Jass::SetSpecialEffectPitch( ef, -90.f );

                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\BloodEffect1.mdx", this.m_target, "chest" ) );
                Jass::DestroyEffect( Jass::AddSpecialEffectTarget( "GeneralEffects\\QQQQQ.mdx", this.m_target, "chest" ) );
                War3Image::DisplaceLinear( this.m_target, angle, 600.f, 1.f, .01f, false, false );
                DamageTarget( this.m_source, this.m_target, dmg );
            }
            else if ( ticks == 75 )
            {
                float dist = GetUnitDistance( this.m_source, this.m_target ) + 600.f;
                float height = dist / 2.f;

                Displacer::Unit::Move( this.m_source, GetUnitAngle( this.m_source, this.m_target ), dist, .8f, .01f, Jass::MathRealClamp( height, 100.f, 250.f ) );
            }
            else if ( ticks == 155 )
            {
                Jass::SetUnitTimeScale( this.m_source, 1.75f );
                Sound::PlayWithVolume( this.m_hero.m_sndQ1, 80.f, 0.f );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\BloodEffect1.mdx", Jass::GetUnitX( this.m_target ), Jass::GetUnitY( this.m_target ) ) );
            }
            else if ( ticks == 205 )
            {
                float dmg = 1000.f + 100.f * Jass::GetHeroLevel( this.m_source ) + Jass::GetHeroInt( this.m_source, true );

                Sound::PlayWithVolume( this.m_hero.m_sndBlood, 60.f, 0.f );
                Jass::DestroyEffect( Jass::AddSpecialEffect( "GeneralEffects\\26.mdx", Jass::GetUnitX( this.m_target ), Jass::GetUnitY( this.m_target ) ) );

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
