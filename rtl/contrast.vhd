library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity contrast is
generic(
	datwidth	:integer	:=5;
	contwidth	:integer	:=4;
	outwidth	:integer	:=8
);
port(
	indat	:in std_logic_vector(datwidth-1 downto 0);
	contrast:in std_logic_vector(contwidth-1  downto 0);

	outdat	:out std_logic_vector(outwidth-1 downto 0)
);
end contrast;

architecture rtl of contrast is
	-- The contrast register only drives the upper 4 bits; the lower (contwidth-4)
	-- bits are fade sub-steps and are zero at the target, so the maximum is
	-- 2^contwidth - 2^(contwidth-4) (60 for contwidth=6, 15 for contwidth=4).
	constant CMAX	:integer := 2**contwidth - 2**(contwidth-4);
	constant DMAX	:integer := 2**datwidth - 1;
	constant SHIFT	:integer := 12;
	-- Scale so that DMAX*CMAX maps exactly to full scale (2^outwidth - 1).
	constant SCALE	:integer := ((2**outwidth - 1) * 2**SHIFT + DMAX*CMAX - 1) / (DMAX*CMAX);
	constant SWID	:integer := 10;
	-- Scale the contrast (changes at most once per frame) instead of the pixel,
	-- so each color goes through a single multiply as in the original design.
	signal	kscaled	:std_logic_vector(contwidth+SWID-1 downto 0);
	signal	keff	:std_logic_vector(contwidth+SWID-5 downto 0);
	signal	mul	:std_logic_vector(datwidth+contwidth+SWID-5 downto 0);
begin
	kscaled<=contrast * conv_std_logic_vector(SCALE, SWID);
	keff<=kscaled(contwidth+SWID-1 downto 4);
	mul<=indat * keff;
	outdat<=mul(SHIFT-4+outwidth-1 downto SHIFT-4);
end rtl;
