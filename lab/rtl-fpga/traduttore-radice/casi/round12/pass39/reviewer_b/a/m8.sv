module t(input logic clk, clkb, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 logic [7:0] w [0:3];
 assign w[0] = a;
 always_ff @(posedge clk) w[1] <= w[0];
 always_ff @(posedge clkb) w[2] <= w[1];
 always_ff @(negedge clk) w[3] <= w[2];
 assign y = w[s];
endmodule
//C clk=2,clkb=6@1
