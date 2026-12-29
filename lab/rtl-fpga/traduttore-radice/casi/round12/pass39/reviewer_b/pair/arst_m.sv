module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
wire k = w[1][0]; always_ff @(posedge clk) begin w[1]<=w[0]; w[2]<=w[1]; end always_ff @(posedge clk or posedge k) if (k) begin w[3]<=5; w[4]<=0; end else begin w[3]<=w[2]; w[4]<=w[3]; end assign y=w[3]; assign z=w[4];
endmodule
//C clk=2
