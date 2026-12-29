module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
function logic [7:0] f(input logic [2:0] k); f = w[k]; endfunction always_ff @(posedge clk) begin w[1]<=a; for(int i=2;i<5;i++) w[i]<=f(3'(i-1)); end assign y=f(s); assign z=w[4];
endmodule
//C clk=2
