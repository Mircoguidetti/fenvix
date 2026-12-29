module t(input logic clk, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 logic [7:0] w [0:3];
 assign w[0] = a;
 wire gck = clk & w[1][0];
 always_ff @(posedge clk) begin w[1] <= w[0]; w[2] <= w[1]; end
 always_ff @(posedge gck) w[3] <= w[2] + w[0];
 assign y = w[s];
endmodule
//C clk=2
