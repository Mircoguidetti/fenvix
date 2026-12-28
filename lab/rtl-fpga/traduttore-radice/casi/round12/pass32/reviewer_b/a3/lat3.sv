module lat3(input clk, input [1:0] s, input [7:0] d, output logic [7:0] a,b,c); always_latch begin case(s) 0:a=d; 1:b=d; 2:c=a^b; 3: if(clk) begin a=8'h1; end endcase end endmodule
