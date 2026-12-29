module q1(input clk, input [7:0] a, output logic [7:0] o, output logic [7:0] p, output logic s);
 localparam logic [7:0] P [0:3] = '{0, 3, 3, 3};
 wire [7:0] k = 5, h = 77; wire [3:0] t = 4'b1011;
 always_ff @(posedge clk) begin o <= a ^ (k + h / P[0]); p <= a + (k | h % P[0]); end
 assign s = a[0] ^ t[P[0] + 2'd3];
endmodule
