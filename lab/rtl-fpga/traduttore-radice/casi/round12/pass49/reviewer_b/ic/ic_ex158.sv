//C clk=2
module ic_ex158(input clk, input [2:0] a0, input signed [31:0] a1, input [7:0] a2, input signed [31:0] a3, output [4:0] ow2, output [63:0] ow3);
  logic signed [7:0] w0; always_ff @(posedge clk) w0 <= {4'($signed(a2) - 3), (a2[4] ? (~(~a2[6:3])) : 4'(a0))};
  logic [39:0] w1; always_ff @(posedge clk) w1 <= 40'(a1[28]);
  logic [4:0] w2; always_ff @(posedge clk) w2 <= 5'(!a3[8]);
  logic signed [63:0] w3; always_ff @(posedge clk) w3 <= ({59'($unsigned(w1) >>> 1), (~(a3[23:19] >> 3))} + {(55'($signed(a3) + 1) & {19'd325080, 36'(w1 >> 2)}), (-({9{a1[25]}}))});
  logic signed [69:0] w4; assign w4 = {{w0[5:0], a2[5:2]}, w3[61:2]};
  logic signed [99:0] w5; always_comb begin w5 = (100'(w3) << w2[1:0]); if (((&w4[44:13]) ^ ~w1[18])) w5 = (a2[1] ? (((100'd496923282 - 100'(w0)) & 100'(a2)) + {100{a3[25]}}) : (100'hcdf069bafcb4d9a4e875a2c73 >> 7'(w2))); end
  assign ow2 = w2, ow3 = w3;
endmodule
