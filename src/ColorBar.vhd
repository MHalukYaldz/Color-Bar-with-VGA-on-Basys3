library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity color_bar_top is
    Port (
        clk       : in  STD_LOGIC;           -- 100 MHz
        reset     : in  STD_LOGIC;
        vga_hs    : out STD_LOGIC;
        vga_vs    : out STD_LOGIC;
        vga_r     : out STD_LOGIC_VECTOR(3 downto 0);
        vga_g     : out STD_LOGIC_VECTOR(3 downto 0);
        vga_b     : out STD_LOGIC_VECTOR(3 downto 0)
    );
end color_bar_top;

architecture Behavioral of color_bar_top is

    component clk_wiz_0
        Port (
            clk_in1 : in  STD_LOGIC;
            reset   : in  STD_LOGIC;
            locked  : out STD_LOGIC;
            clk_out1: out STD_LOGIC
        );
    end component;

    component vga_controller
        Port (
            clk_25MHz : in  STD_LOGIC;
            reset     : in  STD_LOGIC;
            hsync     : out STD_LOGIC;
            vsync     : out STD_LOGIC;
            hcount    : out integer range 0 to 799;
            vcount    : out integer range 0 to 524;
            video_on  : out STD_LOGIC
        );
    end component;

    signal clk_25     : STD_LOGIC;
    signal clk_locked : STD_LOGIC;
    signal pixel_reset : STD_LOGIC;
    
    signal ext_reset_sync : STD_LOGIC_VECTOR(1 downto 0) := "11";
    signal lock_reset_sync : STD_LOGIC_VECTOR(1 downto 0) := "11";
    attribute ASYNC_REG : string;
    attribute ASYNC_REG of ext_reset_sync : signal is "TRUE";
    attribute ASYNC_REG of lock_reset_sync : signal is "TRUE";
    
    signal hsync_s    : STD_LOGIC;
    signal vsync_s    : STD_LOGIC;
    signal h_cnt      : integer range 0 to 799;
    signal v_cnt      : integer range 0 to 524;
    signal video_on_s : STD_LOGIC;
    --signal reset_req  : STD_LOGIC;
    --signal reset_sync : STD_LOGIC_VECTOR(1 downto 0) := "11";
    --attribute ASYNC_REG : string;
    --attribute ASYNC_REG of reset_sync : signal is "TRUE";
    

    signal red_s   : STD_LOGIC_VECTOR(3 downto 0);
    signal green_s : STD_LOGIC_VECTOR(3 downto 0);
    signal blue_s  : STD_LOGIC_VECTOR(3 downto 0);

begin

-----------------------------------------------------------------------------------------------
--    reset_req <= reset OR (not clk_locked);
    
--    process(clk_25, reset_req)
--    begin
--        if reset_req = '1' then
--            reset_sync <= "11";
--        elsif rising_edge(clk_25) then
--            reset_sync <= reset_sync(0) & '0';
--        end if;
--    end process;
    
--    pixel_reset <= reset_sync(1);
-----------------------------------------------------------------------------------------------
--Harici reset senkronizasyonu
process(clk_25, reset)
begin
    if reset = '1' then
        ext_reset_sync <= "11";
    elsif rising_edge(clk_25) then
        ext_reset_sync <= ext_reset_sync(0) & '0';
    end if;
end process;

--MMCM lock reset senkronizasyonu
process(clk_25, clk_locked)
begin
    if clk_locked = '0' then
        lock_reset_sync <= "11";
    elsif rising_edge(clk_25) then
        lock_reset_sync <= lock_reset_sync(0) & '0';
    end if;
end process;

pixel_reset <= ext_reset_sync(1) OR lock_reset_sync(1);
-----------------------------------------------------------------------------------------------

    -- Clock divider 
    U_CLK : clk_wiz_0
        port map (
            clk_in1 => clk,
            reset   => reset,
            locked  => clk_locked,
            clk_out1=> clk_25
        );

    -- VGA controller
    U_VGA : vga_controller
        port map (
            clk_25MHz => clk_25,
            reset     => pixel_reset,
            hsync     => hsync_s,
            vsync     => vsync_s,
            hcount    => h_cnt,
            vcount    => v_cnt,
            video_on  => video_on_s
        );

    -- Color Bar
    -- 640 piksel / 8 renk = Her cubuk 80 piksel
    process(h_cnt, video_on_s)
    begin
        if video_on_s = '0' then
            -- Blanking bolgesinde siyah
            red_s   <= "0000";
            green_s <= "0000";
            blue_s  <= "0000";
        else
            if    h_cnt < 80  then   -- Beyaz
                red_s <= "1111"; green_s <= "1111"; blue_s <= "1111";
            elsif h_cnt < 160 then   -- Sarı
                red_s <= "1111"; green_s <= "1111"; blue_s <= "0000";
            elsif h_cnt < 240 then   -- Cyan
                red_s <= "0000"; green_s <= "1111"; blue_s <= "1111";
            elsif h_cnt < 320 then   -- Yeşil
                red_s <= "0000"; green_s <= "1111"; blue_s <= "0000";
            elsif h_cnt < 400 then   -- Macenta
                red_s <= "1111"; green_s <= "0000"; blue_s <= "1111";
            elsif h_cnt < 480 then   -- Kırmızı
                red_s <= "1111"; green_s <= "0000"; blue_s <= "0000";
            elsif h_cnt < 560 then   -- Mavi
                red_s <= "0000"; green_s <= "0000"; blue_s <= "1111";
            else                     -- Siyah
                red_s <= "0000"; green_s <= "0000"; blue_s <= "0000";
            end if;
        end if;
    end process;

--    vga_hs <= hsync_s;
--    vga_vs <= vsync_s;
--    vga_r  <= red_s;
--    vga_g  <= green_s;
--    vga_b  <= blue_s;

-- Çıkışları register lansın
    process(clk_25)
    begin
        if rising_edge(clk_25) then
            if pixel_reset = '1' then
                vga_hs <= '1';
                vga_vs <= '1';
                
                vga_r <= "0000";
                vga_g <= "0000";
                vga_b <= "0000";
            else
                vga_hs <= hsync_s;
                vga_vs <= vsync_s;
                vga_r  <= red_s;  
                vga_g  <= green_s;
                vga_b  <= blue_s; 
            end if;
        end if;
    end process;

end Behavioral;