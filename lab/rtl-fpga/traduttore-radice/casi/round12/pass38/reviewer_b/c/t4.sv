module t4(input clk, input [7:0] a, input [7:0] d, output logic [7:0] o, output logic s, output logic [3:0] u);
 localparam logic [3:0] P [0:3] = '{9, 1, 1, 1};
 wire [3:0] j = 0;
 assign s = a[0] ^ d[j + P[0]];
 always_ff @(posedge clk) begin o <= a + {7'b0, d[j + P[0]]}; u <= a[3:0] ^ 4'(d[j + P[0] +: 2]); end
endmodule
