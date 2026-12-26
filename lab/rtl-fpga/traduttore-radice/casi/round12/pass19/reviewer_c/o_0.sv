// ==a1
module t(input clk, input rst_n, input [7:0] d, input we, input [2:0] wa, ra, output reg [7:0] q, output full);
reg [7:0] m [0:7]; reg [3:0] wp, rp; assign full = (wp - rp) == 4'd8;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; end else begin if (we && !full) begin m[wp[2:0]] <= d; wp <= wp + 1; end if (wp != rp) begin q <= m[rp[2:0]]; rp <= rp + 1; end end
endmodule
// ==a2
module t(input clk, input [3:0] req, output reg [3:0] gnt);
reg [1:0] last; always_ff @(posedge clk) begin gnt <= 0; for (int i = 1; i <= 4; i++) begin automatic int k = (last + i) % 4; if (req[k]) begin gnt <= 1 << k; last <= k; break; end end end
endmodule
// ==a3
module t(input clk, input [7:0] a, output logic [7:0] q);
typedef struct packed {logic [2:0] op; logic signed [4:0] im;} i_t; i_t i; assign i = a; logic signed [7:0] acc;
always_ff @(posedge clk) unique case (i.op) 0: acc <= acc + i.im; 1: acc <= acc >>> i.im[1:0]; 2: acc <= i.im * 3; 3: acc <= acc < i.im ? 1 : -1; default: acc <= {i.im, i.op}; endcase
assign q = acc;
endmodule
// ==a4
module t(input clk, input [31:0] a, input [4:0] s, output reg [31:0] q, output reg [5:0] c);
function automatic [5:0] clz(input [31:0] x); for (int i = 31; i >= 0; i--) if (x[i]) return 31 - i; return 32; endfunction
always_ff @(posedge clk) begin c <= clz(a); q <= (a << s) | (a >> (32 - s)); end
endmodule
// ==a5
interface bus(input clk); logic v; logic [7:0] d; modport m(output v, d); modport s(input v, d); endinterface
module p(input clk, input [7:0] a, bus.m b); always_ff @(posedge clk) begin b.v <= ^a; b.d <= a + 1; end endmodule
module c(input clk, bus.s b, output reg [7:0] q); always_ff @(posedge clk) if (b.v) q <= b.d; endmodule
module t(input clk, input [7:0] a, output [7:0] q); bus b(clk); p x(clk, a, b); c y(clk, b, q); endmodule
// ==a6
module t(input clk, input [7:0] a, output reg [7:0] q);
wire [2:0] sel = 3'd5; wire [7:0] tbl [0:3]; assign tbl[0]=1; assign tbl[1]=2; assign tbl[2]=3; assign tbl[3]=4;
always_ff @(posedge clk) if (tbl[sel] == 2) q <= a; else q <= ~a;
endmodule
// ==a7
module t(input clk, input [7:0] a, output reg [7:0] q);
wire [3:0] sh = 4'd9; always_ff @(posedge clk) if ((8'hff >> sh) == a[0]) q <= a; else q <= a << sh;
endmodule
// ==a8
module t(input clk, input [7:0] a, output reg [7:0] q);
wire [2:0] i = 3'd6; wire [5:0] k = 6'h2a;
always_ff @(posedge clk) if (k[i]) q <= a; else q <= ~a;
endmodule
// ==a9
module t(input clk, input [7:0] a, output reg [7:0] q);
wire [2:0] i = 3'd4; wire [5:0] k = 6'h2a;
always_ff @(posedge clk) if (k[i +: 4] == 2) q <= a; else q <= ~a;
endmodule
