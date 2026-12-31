//C k03 clk=2
// tri state internal bus, descending unpacked ranges, slices of arrays, array assignments
module drv #(parameter W = 8)(input oe, input [W-1:0] d, inout wire [W-1:0] b); assign b = oe ? d : 'z; endmodule
module k03 #(parameter N = 4, W = 8)(input clk, input [$clog2(N)-1:0] s, input en, input [W-1:0] d [N-1:0], output logic [W-1:0] q, output logic [W-1:0] sh [N-1:0], output logic [W-1:0] sl [2], output logic eq);
  wire [W-1:0] bus; for (genvar i = 0; i < N; i++) drv #(W) u(.oe(en && s == i), .d(d[i]), .b(bus));
  always_ff @(posedge clk) begin if (en) q <= bus; sh[N-1:1] <= sh[N-2:0]; sh[0] <= d[s]; sl <= sh[2:1]; eq <= sh[1:0] == d[1:0]; end
endmodule
