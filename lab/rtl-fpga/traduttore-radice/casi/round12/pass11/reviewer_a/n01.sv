module n01(input clk, input [7:0] a, b, input [2:0] s, output logic [7:0] y, z, output logic [63:0] w);
 wire [7:0] gain = 8'd1; wire [7:0] off = 8'd0;
 assign y = (a * gain + off) / a;
 always_ff @(posedge clk) z <= s[0] ? ((a & 8'hff) / a) : b / (gain + off);
 always_ff @(posedge clk) w <= {8{a}} / {8{a & {8{gain[0]}}}};
endmodule
