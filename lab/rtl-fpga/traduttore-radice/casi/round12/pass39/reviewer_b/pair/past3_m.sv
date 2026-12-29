module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
always_ff @(posedge clk) begin w[1]<=a; w[2]<=$past(w[1]); w[3]<=w[2]; w[4]<= $stable(w[1]) ? w[3] : 0; end assign y=w[3]; assign z=w[4];
endmodule
//C clk=2
