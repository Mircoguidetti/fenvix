module t(input clk,input [3:0] m,input [3:0][7:0] x,output logic [3:0][7:0] q); logic [7:0] w[4]; always_ff @(posedge clk) if(m[0]) w[2'(3)]<=x[0]; assign q={w[0],w[1],w[2],w[3]}; endmodule
