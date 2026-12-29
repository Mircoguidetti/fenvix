module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
always @(w[1] or s) z = w[2] ^ s; always_ff @(posedge clk) begin w[1]<=a; for(int i=2;i<5;i++) w[i]<=w[i-1]; end assign y=w[4];
endmodule
//C clk=2
