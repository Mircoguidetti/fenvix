module j2 (input clk, input [79:0] v, input [6:0] i, input [7:0] a, b, input [2:0] k, output logic [7:0] q, output logic [15:0] y, output logic [7:0] z);
  logic [7:0] t [5]; logic [7:0] acc;
  always_ff @(posedge clk) begin t[k] <= a; q <= t[k] + v[i +: 8]; if (a > b) acc <= acc + v[i +: 8]; else if (a == b) acc <= acc - 8'd1; z <= acc ^ (a & b); end
  assign y = {v[i[6:2] * 5 +: 8], a - b} >> k;
endmodule
