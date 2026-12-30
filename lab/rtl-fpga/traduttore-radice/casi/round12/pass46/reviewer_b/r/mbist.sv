module ram2 #(A=4,D=8,parameter INIT=0) (input clka, clkb, input ena, wea, input [A-1:0] aa, ab, input [D-1:0] da, output reg [D-1:0] qa, qb); (* ram_style="block" *) reg [D-1:0] mem [2**A-1:0]; integer i; initial for (i=0;i<2**A;i=i+1) mem[i] = INIT*i;
 always @(posedge clka) if (ena) begin if (wea) mem[aa] <= da; qa <= mem[aa]; end always @(posedge clkb) qb <= mem[ab]; endmodule
module mbist (input clk, rst, go, output reg done, fail, output [7:0] x, input [3:0] peek, input [15:0] inj);
 enum {IDLE, W0, R0W1, R1W0, FIN} s; reg [3:0] a, a1; reg v1, e1; wire [7:0] q; reg we; reg [7:0] d; logic en;
 always_comb begin we = 0; d = 0; en = 0; case (s) W0: {en, we, d} = {2'b11, 8'h00}; R0W1: begin en = 1; we = 1; d = '1; end R1W0: begin en = 1; we = 1; end endcase d ^= inj[a] ? 8'h10 : 8'h0; end
 always_ff @(posedge clk) if (rst) begin s <= IDLE; {done, fail, v1} <= '0; a <= '0; end else begin v1 <= en & (s != W0); e1 <= s == R1W0; if (v1 && q !== {8{e1}}) fail <= 1;
  case (s) IDLE: if (go) begin s <= W0; done <= 0; a <= 0; end W0, R0W1, R1W0: begin a <= a + 1; if (&a) s <= s.next(); end FIN: begin done <= 1; s <= s.first; end endcase end
 ram2 #(.INIT(3)) m(.clka(clk), .clkb(clk), .ena(en), .wea(we), .aa(a), .ab(peek), .da(d), .qa(q), .qb(x));
endmodule
