
module s1(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] m [16]; logic [4:0] wp, rp; wire full = wp[4] != rp[4] && wp[3:0] == rp[3:0]; wire emp = wp == rp; always_ff @(posedge clk or posedge rst) if (rst) {wp, rp} <= 0; else begin if (v && !full) begin m[wp[3:0]] <= a; wp <= wp + 1; end if (e && !emp) rp <= rp + 1; end assign q = m[rp[3:0]]; always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + q : r;
endmodule
