-- Retro App Database Schema

-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username TEXT UNIQUE NOT NULL,
    display_name TEXT NOT NULL,
    bio TEXT,
    avatar_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Paperclips (direct connections between users)
CREATE TABLE paperclips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    connected_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, connected_user_id)
);

-- Network graph (cached view of all visible users and their degrees)
CREATE TABLE network_graph (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    visible_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    degree INTEGER NOT NULL, -- 1 = direct connection, 2 = friend of friend, etc.
    UNIQUE(user_id, visible_user_id)
);

-- Posts
CREATE TABLE posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content_type TEXT NOT NULL CHECK (content_type IN ('text', 'image', 'video')),
    text_content TEXT,
    media_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_paperclips_user_id ON paperclips(user_id);
CREATE INDEX idx_paperclips_connected_user_id ON paperclips(connected_user_id);
CREATE INDEX idx_network_graph_user_id ON network_graph(user_id);
CREATE INDEX idx_network_graph_visible_user_id ON network_graph(visible_user_id);
CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_posts_created_at ON posts(created_at DESC);

-- Row Level Security (RLS)

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE paperclips ENABLE ROW LEVEL SECURITY;
ALTER TABLE network_graph ENABLE ROW LEVEL SECURITY;
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;

-- Users policies
CREATE POLICY "Users are viewable by authenticated users"
    ON users FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Users can update their own profile"
    ON users FOR UPDATE
    TO authenticated
    USING (auth.uid() = id);

-- Paperclips policies
CREATE POLICY "Users can view their own paperclips"
    ON paperclips FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

CREATE POLICY "Users can create paperclips"
    ON paperclips FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own paperclips"
    ON paperclips FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id);

-- Network graph policies
CREATE POLICY "Users can view their own network graph"
    ON network_graph FOR SELECT
    TO authenticated
    USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their own network graph"
    ON network_graph FOR ALL
    TO authenticated
    USING (auth.uid() = user_id);

-- Posts policies
CREATE POLICY "Users can view posts from their network"
    ON posts FOR SELECT
    TO authenticated
    USING (
        -- User can see posts from users in their network
        EXISTS (
            SELECT 1 FROM network_graph
            WHERE network_graph.user_id = auth.uid()
            AND network_graph.visible_user_id = posts.user_id
        )
        -- Or their own posts
        OR auth.uid() = posts.user_id
    );

CREATE POLICY "Users can create their own posts"
    ON posts FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own posts"
    ON posts FOR UPDATE
    TO authenticated
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own posts"
    ON posts FOR DELETE
    TO authenticated
    USING (auth.uid() = user_id);

-- Storage bucket for post media
INSERT INTO storage.buckets (id, name, public)
VALUES ('posts', 'posts', true);

-- Storage policies
CREATE POLICY "Users can upload post media"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'posts');

CREATE POLICY "Post media is publicly accessible"
    ON storage.objects FOR SELECT
    TO public
    USING (bucket_id = 'posts');
