module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
logic [1:0] rs = 0; always_ff @(posedge clk) rs <= {rs[0],1'b1}; always_ff @(posedge clk or negedge rs[1]) if(!rs[1]) begin w[1]<=1; w[2]<=2; w[3]<=3; w[4]<=4; end else for(int i=1;i<5;i++) w[i]<=w[i-1]; assign y=w[3]; assign z=w[4];
endmodule
//C clk=2
