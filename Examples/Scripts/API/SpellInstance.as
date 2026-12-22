class SpellInstance
{
    timer m_timer = nil;
    uint m_tick = 0;
    bool m_skipTick = false;
    array<int> m_counters;

    player m_owner = nil;
    ability m_ability = nil;
    unit m_source = nil;
    unit m_target = nil;
    group m_enumGroup = nil;
    array<timer> m_timers;
    array<group> m_groups;
    array<effect> m_effects;
    array<sound> m_sounds;

    uint m_unitTypeId = 0;
    uint m_heroLevel = 0;
    uint m_abilityTypeId = 0;
    uint m_abilityLevel = 0;

    float m_sourceX = 0.f;
    float m_sourceY = 0.f;
    float m_targetX = 0.f;
    float m_targetY = 0.f;
    float m_facing = 0.f;
    float m_angle = 0.f;
    float m_distance = 0.f;

    CallbackFunc@ m_customTick = null; // Optional external callback if you don't want to subclass SpellInstance

    void Init
    (
        ability ability,
        unit source,
        unit target,
        float targetX,
        float targetY,
        CallbackFunc@ act = null        
    )
    {
        this.m_ability = ability;
        this.m_source = source;
        this.m_target = target;
        this.m_targetX = targetX;
        this.m_targetY = targetY;
        @this.m_customTick = @act;

        if ( this.m_ability != nil )
        {
            this.m_abilityTypeId = Jass::GetAbilityTypeId( this.m_ability );
            this.m_abilityLevel = Jass::GetAbilityLevel( this.m_ability );
        }

        if ( this.m_source != nil )
        {
            this.m_unitTypeId = Jass::GetUnitTypeId( this.m_source );
            this.m_heroLevel = Jass::GetHeroLevel( this.m_source );
            this.m_owner = Jass::GetOwningPlayer( this.m_source );
            this.m_sourceX = Jass::GetUnitX( this.m_source );
            this.m_sourceY = Jass::GetUnitY( this.m_source );
            this.m_facing = Jass::GetUnitFacing( this.m_source );
        }

        if ( this.m_target != nil )
        {
            this.m_targetX = Jass::GetUnitX( this.m_target );
            this.m_targetY = Jass::GetUnitY( this.m_target );
        }

        this.m_angle = ( this.m_sourceX == this.m_targetX && this.m_sourceY == this.m_targetY )
            ? this.m_facing
            : Jass::MathAngleBetweenPoints( this.m_sourceX, this.m_sourceY, this.m_targetX, this.m_targetY );

        this.m_distance = Jass::MathDistanceBetweenPoints( this.m_sourceX, this.m_sourceY, this.m_targetX, this.m_targetY );
    }

    void Init()
    {
        this.Init
        (
            Jass::GetSpellAbility(),
            Jass::GetTriggerUnit(),
            Jass::GetSpellTargetUnit(),
            Jass::GetSpellTargetX(),
            Jass::GetSpellTargetY()
        );
    }

    ~SpellInstance()
    {
        this.Release(true);
    }

    SpellInstance
    (
        ability ability,
        unit source,
        unit target,
        float targetX,
        float targetY,
        CallbackFunc@ act = null
    )
    {
        this.Init( ability, source, target, targetX, targetY, act );
    }

    SpellInstance()
    {
        this.Init();
    }

    SpellInstance( bool autoInit, CallbackFunc@ act )
    {
        if ( autoInit )
        {
            this.Init();
        }

        @this.m_customTick = @act;
    }

    void Start( float timeout = .01f, bool periodic = true )
    {
        if ( this.m_timer != nil )
        {
            this.Release( false );
        }

        this.m_timer = Jass::CreateTimer();
        Jass::TimerStart
        (
            this.m_timer,
            timeout,
            periodic,
            CallbackFunc( this.InternalTick )
        );
    }

    void InternalTick()
    {
        if ( !( this.m_customTick is null ) )
        {
            this.m_customTick();
        }
        else
        {
            this.OnTick();
        }
    }

    void OnTick()
    {

    }

    int Tick()
    {
        int current = this.m_tick;

        if ( this.m_skipTick )
        {
            return current;
        }

        this.m_tick++;
        return current;
    }

    bool Counter( int id, int max )
    {
        if ( id < 0 )
        {
            return false;
        }

        if ( uint( id ) >= this.m_counters.length() )
        {
            uint oldLen = this.m_counters.length();
            this.m_counters.resize( id + 1 );

            for ( uint i = oldLen; i < this.m_counters.length(); i++ )
            {
                this.m_counters[i] = -1;
            }
        }

        int count = this.m_counters[id];

        if ( count == -1 )
        {
            this.m_counters[id] = 0;
            return true;
        }

        if ( count + 1 >= max )
        {
            this.m_counters[id] = 0;
            return true;
        }

        this.m_counters[id] = count + 1;
        return false;
    }

    bool IsStopCast()
    {
        return this.m_target == nil && Jass::IsTerrainPathable( this.m_targetX, this.m_targetY, Jass::PATHING_TYPE_WALKABILITY );
    }

    bool Stop( int mod )
    {
        if ( mod == 0 )
        {
            return Jass::GetUnitCurrentLife( this.m_source ) <= 0.f;
        }

        return Jass::GetUnitCurrentLife( this.m_source ) <= 0.f || Jass::GetUnitCurrentLife( this.m_target ) <= 0.f;
    }

    void Release( bool extraClean = true )
    {
        if ( this.m_timer == nil )
        {
            return;
        }

        Jass::PauseTimer( this.m_timer );

        if ( extraClean )
        {
            if ( this.m_source != nil )
            {
                if ( Jass::IsUnitPaused( this.m_source ) )
                {
                    Jass::PauseUnit( this.m_source, false );
                    Jass::IssueImmediateOrder( this.m_source, "stop" );
                }

                Jass::SetUnitTimeScale( this.m_source, 1.f );
                Jass::ShowUnit( this.m_source, true );
                Jass::SetUnitPathing( this.m_source, true );
                Jass::SetUnitInvulnerable( this.m_source, false );
                Jass::SetUnitVertexColor( this.m_source, 255, 255, 255, 255 );
            }

            for ( uint i = 0; i < this.m_timers.length(); i++ )
            {
                Jass::PauseTimer( this.m_timers[i] );
                Jass::DestroyTimer( this.m_timers[i] );
            }

            for ( uint i = 0; i < this.m_groups.length(); i++ )
            {
                Jass::DestroyGroup( this.m_groups[i] );
            }

            for ( uint i = 0; i < this.m_effects.length(); i++ )
            {
                Jass::DestroyEffect( this.m_effects[i] );
            }

            for ( uint i = 0; i < this.m_sounds.length(); i++ )
            {
                Jass::RemoveSound( this.m_sounds[i] );
            }
            
            this.m_timers.resize(0);
            this.m_groups.resize(0);
            this.m_effects.resize(0);
            this.m_sounds.resize(0);
        }

        Jass::DestroyTimer( this.m_timer );
        this.m_timer = nil;
    }
}