module t5(input clk, input [7:0] a, input [7:0] d, output logic [7:0] o, output logic s, output logic [3:0] u);
 localparam logic [3:0] P [5:2] = '{9, 1, 1, 1};
 
 assign s = a[0] ^ d[P[5]];
 always_ff @(posedge clk) begin o <= a + {7'b0, d[P[5]]}; u <= a[3:0] ^ 4'(d[P[5] +: 2]); end
endmodule
