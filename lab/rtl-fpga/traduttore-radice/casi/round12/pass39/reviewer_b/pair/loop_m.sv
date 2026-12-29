module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
always_ff @(posedge clk) begin for (int i=0;i<4;i++) begin w[i+1]<=w[i]; if (w[i+1][0]) w[i+1]<=w[i+1]+1; end end assign y=w[2]; assign z=w[4];
endmodule
//C clk=2
