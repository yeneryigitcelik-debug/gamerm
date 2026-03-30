import Foundation

// MARK: - PostgreSQL Veritabani Semasi
// Supabase (self-hosted on Hetzner) icin tam veritabani tablo yapisi.
// Bu SQL'ler Supabase Dashboard veya psql ile calistirilmalidir.

enum DatabaseSchema {

    static let createTables = """
    -- Kullanicilar tablosu
    CREATE TABLE IF NOT EXISTS users (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        auth_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
        display_name TEXT NOT NULL,
        gamer_tag TEXT UNIQUE NOT NULL,
        age INTEGER NOT NULL CHECK (age >= 18),
        gender TEXT NOT NULL DEFAULT 'other',
        bio TEXT DEFAULT '',
        photos TEXT[] DEFAULT '{}',
        avatar_url TEXT,
        latitude DOUBLE PRECISION,
        longitude DOUBLE PRECISION,
        is_premium BOOLEAN DEFAULT false,
        xp_points INTEGER DEFAULT 0,
        level INTEGER DEFAULT 1,
        last_active TIMESTAMPTZ DEFAULT now(),
        created_at TIMESTAMPTZ DEFAULT now(),
        is_verified BOOLEAN DEFAULT false,
        report_count INTEGER DEFAULT 0,
        blocked_users UUID[] DEFAULT '{}',
        -- Gamer profil alanlari (flat, JSONB degil — sorgulanabilirlik icin)
        favorite_games JSONB DEFAULT '[]',
        platforms TEXT[] DEFAULT '{}',
        gaming_style TEXT DEFAULT 'casual',
        skill_level TEXT DEFAULT 'average',
        play_schedule JSONB DEFAULT '{}',
        steam_id TEXT,
        riot_id TEXT,
        xbox_gamertag TEXT,
        psn_id TEXT,
        nintendo_fc TEXT,
        discord_tag TEXT,
        twitch_username TEXT,
        favorite_genres TEXT[] DEFAULT '{}',
        weekly_play_hours JSONB DEFAULT '{"min": 0, "max": 10}',
        looking_for TEXT[] DEFAULT '{}',
        personality_traits TEXT[] DEFAULT '{}',
        -- Eslesme tercihleri
        pref_age_min INTEGER DEFAULT 18,
        pref_age_max INTEGER DEFAULT 99,
        pref_max_distance INTEGER DEFAULT 50,
        pref_genders TEXT[] DEFAULT '{}',
        pref_platforms TEXT[] DEFAULT '{}',
        pref_genres TEXT[] DEFAULT '{}',
        pref_skill_levels TEXT[] DEFAULT '{}',
        pref_must_play_games JSONB DEFAULT '[]',
        pref_play_schedule TEXT,
        pref_show_verified_only BOOLEAN DEFAULT false,
        pref_show_online_only BOOLEAN DEFAULT false
    );

    CREATE INDEX idx_users_gamer_tag ON users(gamer_tag);
    CREATE INDEX idx_users_auth_id ON users(auth_id);
    CREATE INDEX idx_users_last_active ON users(last_active);
    CREATE INDEX idx_users_level ON users(level DESC);
    CREATE INDEX idx_users_location ON users(latitude, longitude);

    -- Swipe'lar tablosu
    CREATE TABLE IF NOT EXISTS swipes (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        swiper_id UUID REFERENCES users(id) ON DELETE CASCADE,
        swiped_id UUID REFERENCES users(id) ON DELETE CASCADE,
        direction TEXT NOT NULL CHECK (direction IN ('like', 'nope', 'super_like')),
        created_at TIMESTAMPTZ DEFAULT now(),
        UNIQUE(swiper_id, swiped_id)
    );

    CREATE INDEX idx_swipes_swiper ON swipes(swiper_id);
    CREATE INDEX idx_swipes_swiped ON swipes(swiped_id);
    CREATE INDEX idx_swipes_direction ON swipes(direction);

    -- Eslesmeler tablosu
    CREATE TABLE IF NOT EXISTS matches (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user1_id UUID REFERENCES users(id) ON DELETE CASCADE,
        user2_id UUID REFERENCES users(id) ON DELETE CASCADE,
        common_games JSONB DEFAULT '[]',
        compatibility_score DOUBLE PRECISION DEFAULT 0,
        matched_at TIMESTAMPTZ DEFAULT now(),
        is_active BOOLEAN DEFAULT true,
        game_invite_sent BOOLEAN DEFAULT false,
        last_message_text TEXT,
        last_message_at TIMESTAMPTZ,
        UNIQUE(user1_id, user2_id)
    );

    CREATE INDEX idx_matches_user1 ON matches(user1_id);
    CREATE INDEX idx_matches_user2 ON matches(user2_id);

    -- Mesajlar tablosu
    CREATE TABLE IF NOT EXISTS messages (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        match_id UUID REFERENCES matches(id) ON DELETE CASCADE,
        sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
        content TEXT NOT NULL,
        type TEXT DEFAULT 'text',
        is_read BOOLEAN DEFAULT false,
        created_at TIMESTAMPTZ DEFAULT now()
    );

    CREATE INDEX idx_messages_match ON messages(match_id);
    CREATE INDEX idx_messages_created ON messages(created_at);

    -- LFG Gonderileri tablosu
    CREATE TABLE IF NOT EXISTS lfg_posts (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        author_id UUID REFERENCES users(id) ON DELETE CASCADE,
        game JSONB NOT NULL,
        platform TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT DEFAULT '',
        rank_requirement TEXT,
        slots_total INTEGER NOT NULL DEFAULT 5,
        slots_filled INTEGER NOT NULL DEFAULT 1,
        participants UUID[] DEFAULT '{}',
        scheduled_time TIMESTAMPTZ,
        is_active BOOLEAN DEFAULT true,
        created_at TIMESTAMPTZ DEFAULT now()
    );

    CREATE INDEX idx_lfg_active ON lfg_posts(is_active, created_at DESC);

    -- Etkinlikler tablosu
    CREATE TABLE IF NOT EXISTS events (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        title TEXT NOT NULL,
        description TEXT DEFAULT '',
        game JSONB,
        event_type TEXT NOT NULL,
        platform TEXT,
        host_id UUID REFERENCES users(id) ON DELETE CASCADE,
        host_name TEXT NOT NULL,
        participants UUID[] DEFAULT '{}',
        max_participants INTEGER NOT NULL DEFAULT 50,
        team_size INTEGER,
        start_date TIMESTAMPTZ NOT NULL,
        end_date TIMESTAMPTZ,
        is_active BOOLEAN DEFAULT true,
        is_recurring BOOLEAN DEFAULT false,
        recurring_schedule TEXT,
        prize_description TEXT,
        rank_requirement TEXT,
        entry_fee INTEGER,
        cover_image_url TEXT,
        rules TEXT,
        created_at TIMESTAMPTZ DEFAULT now()
    );

    CREATE INDEX idx_events_active ON events(is_active, start_date);

    -- Raporlar tablosu
    CREATE TABLE IF NOT EXISTS reports (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        reporter_id UUID REFERENCES users(id) ON DELETE CASCADE,
        reported_id UUID REFERENCES users(id) ON DELETE CASCADE,
        reason TEXT NOT NULL,
        created_at TIMESTAMPTZ DEFAULT now()
    );

    -- Bildirimler tablosu
    CREATE TABLE IF NOT EXISTS notifications (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID REFERENCES users(id) ON DELETE CASCADE,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT DEFAULT '',
        data JSONB DEFAULT '{}',
        is_read BOOLEAN DEFAULT false,
        created_at TIMESTAMPTZ DEFAULT now()
    );

    CREATE INDEX idx_notifications_user ON notifications(user_id, created_at DESC);
    """

    // Row Level Security politikalari
    static let createRLS = """
    -- RLS'yi etkinlestir
    ALTER TABLE users ENABLE ROW LEVEL SECURITY;
    ALTER TABLE swipes ENABLE ROW LEVEL SECURITY;
    ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
    ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
    ALTER TABLE lfg_posts ENABLE ROW LEVEL SECURITY;
    ALTER TABLE events ENABLE ROW LEVEL SECURITY;
    ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
    ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

    -- Users: herkes okuyabilir, sadece kendi profilini duzenleyebilir
    CREATE POLICY "Users are viewable by authenticated users" ON users
        FOR SELECT USING (auth.role() = 'authenticated');
    CREATE POLICY "Users can update own profile" ON users
        FOR UPDATE USING (auth.uid() = auth_id);
    CREATE POLICY "Users can insert own profile" ON users
        FOR INSERT WITH CHECK (auth.uid() = auth_id);

    -- Swipes: sadece kendi swipe'larini gorebilir/olusturabilir
    CREATE POLICY "Users can view own swipes" ON swipes
        FOR SELECT USING (auth.uid()::text = swiper_id::text);
    CREATE POLICY "Users can create swipes" ON swipes
        FOR INSERT WITH CHECK (auth.uid()::text = swiper_id::text);

    -- Matches: sadece kendi eslesmelerini gorebilir
    CREATE POLICY "Users can view own matches" ON matches
        FOR SELECT USING (
            auth.uid()::text = user1_id::text OR auth.uid()::text = user2_id::text
        );

    -- Messages: sadece eslestigi kisilerle mesajlari gorebilir
    CREATE POLICY "Users can view match messages" ON messages
        FOR SELECT USING (
            EXISTS (
                SELECT 1 FROM matches
                WHERE matches.id = messages.match_id
                AND (auth.uid()::text = matches.user1_id::text OR auth.uid()::text = matches.user2_id::text)
            )
        );
    CREATE POLICY "Users can send messages to matches" ON messages
        FOR INSERT WITH CHECK (auth.uid()::text = sender_id::text);

    -- LFG: herkes gorebilir, sadece yazar silebilir
    CREATE POLICY "LFG posts are viewable by all" ON lfg_posts
        FOR SELECT USING (auth.role() = 'authenticated');
    CREATE POLICY "Users can create LFG posts" ON lfg_posts
        FOR INSERT WITH CHECK (auth.uid()::text = author_id::text);
    CREATE POLICY "Authors can update own LFG posts" ON lfg_posts
        FOR UPDATE USING (auth.uid()::text = author_id::text);
    CREATE POLICY "Authors can delete own LFG posts" ON lfg_posts
        FOR DELETE USING (auth.uid()::text = author_id::text);

    -- Events: herkes gorebilir
    CREATE POLICY "Events are viewable by all" ON events
        FOR SELECT USING (auth.role() = 'authenticated');
    CREATE POLICY "Users can create events" ON events
        FOR INSERT WITH CHECK (auth.uid()::text = host_id::text);
    CREATE POLICY "Hosts can update own events" ON events
        FOR UPDATE USING (auth.uid()::text = host_id::text);

    -- Notifications: sadece kendi bildirimlerini gorebilir
    CREATE POLICY "Users can view own notifications" ON notifications
        FOR SELECT USING (auth.uid()::text = user_id::text);
    CREATE POLICY "Users can update own notifications" ON notifications
        FOR UPDATE USING (auth.uid()::text = user_id::text);
    """

    // Storage bucket'lari
    static let createBuckets = """
    -- Supabase Storage bucket'lari
    INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', true);
    INSERT INTO storage.buckets (id, name, public) VALUES ('photos', 'photos', true);
    INSERT INTO storage.buckets (id, name, public) VALUES ('game-covers', 'game-covers', true);

    -- Storage RLS
    CREATE POLICY "Avatar images are publicly accessible" ON storage.objects
        FOR SELECT USING (bucket_id = 'avatars');
    CREATE POLICY "Users can upload own avatar" ON storage.objects
        FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
    CREATE POLICY "Users can update own avatar" ON storage.objects
        FOR UPDATE USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

    CREATE POLICY "Photo images are publicly accessible" ON storage.objects
        FOR SELECT USING (bucket_id = 'photos');
    CREATE POLICY "Users can upload own photos" ON storage.objects
        FOR INSERT WITH CHECK (bucket_id = 'photos' AND auth.uid()::text = (storage.foldername(name))[1]);
    CREATE POLICY "Users can delete own photos" ON storage.objects
        FOR DELETE USING (bucket_id = 'photos' AND auth.uid()::text = (storage.foldername(name))[1]);
    """

    // Supabase Realtime icin publication
    static let enableRealtime = """
    -- Realtime icin tablolari etkinlestir (chat ve bildirimler icin)
    ALTER PUBLICATION supabase_realtime ADD TABLE messages;
    ALTER PUBLICATION supabase_realtime ADD TABLE notifications;
    ALTER PUBLICATION supabase_realtime ADD TABLE matches;
    """
}
