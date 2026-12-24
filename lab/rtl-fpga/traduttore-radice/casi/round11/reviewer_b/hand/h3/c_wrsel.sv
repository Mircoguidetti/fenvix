//C clk=2
module c_wrsel(input clk, input [7:0] d, input [6:0] s, output reg [99:0] q, output reg [39:0] p, output reg [19:0] r); always @(posedge clk) begin q[s +: 8] <= d; p[s[5:0] +: 8] <= d; r[s[4:0] +: 8] <= d; end endmodule
