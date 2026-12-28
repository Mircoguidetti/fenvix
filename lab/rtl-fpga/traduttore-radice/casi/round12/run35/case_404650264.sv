//C clk=4@0,ck=6@1 rst
module case_404650264(input clk, ck, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [129:0] o_rm1r, output [129:0] o_rm1q, output [32:0] o_sk2t, output [6:0] o_sk2sp, output [0:0] o_rm3r);
logic [129:0] rm1m [32];  wire [4:0] rm1a = 5'(5'(a)), rm1b = 5'(5'(-(5'(c)))); wire [129:0] rm1be = $signed(((a >> 1) & a)); wire [129:0] rm1d = (c | (a & $unsigned('0))); logic [129:0] rm1q, rm1r; always_ff @(posedge clk) begin if (en) rm1m[rm1a] <= rm1d; if (((a <= c[3:0]) ^ !(f ^ (f ^ en)))) rm1m[rm1b] <= rm1m[rm1a] ^ 1; rm1q <= rm1m[rm1a]; end
logic rm1le; always_latch if (!clk) rm1r = rm1m[rm1b];
logic [32:0] sk2m [64]; logic [6:0] sk2sp; wire sk2pu = a[13] && sk2sp < 64, sk2po = (((rm1r + a) != (rm1r | rm1r)) && en) && sk2sp != 0; wire [32:0] sk2t = sk2sp == 0 ? '0 : sk2m[sk2sp - 1]; always @(posedge clk or posedge rst) if (rst) sk2sp <= 0; else begin case ({sk2pu, sk2po}) 2'b10: begin sk2m[sk2sp] <= 33'($signed(((63554 - b) % 8'sd7))); sk2sp <= sk2sp + 1; end 2'b01: sk2sp <= sk2sp - 1; 2'b11: sk2m[sk2sp - 1'b1] <= 33'(($signed((-13 | '0)) + ($unsigned(a) << 2))); endcase end
logic [0:0] rm3m [0:63];  wire [5:0] rm3a = 6'(c[3:3]), rm3b = 6'((('1 << c) ^ $unsigned((c - c)))); wire [0:0] rm3be = (1'b0 ^ (f ? (sk2t | sk2sp) : rm1q)); wire [0:0] rm3d = -(1'(rm1q)); logic [0:0] rm3q, rm3r; always_ff @(posedge clk) begin if (b[4]) rm3m[rm3a] <= rm3d; if (en) rm3m[rm3b] <= rm3m[rm3a] ^ 1;  end
assign rm3r = rm3m[rm3b];
assign o_rm1r = rm1r;
assign o_rm1q = rm1q;
assign o_sk2t = sk2t;
assign o_sk2sp = sk2sp;
assign o_rm3r = rm3r;
endmodule
