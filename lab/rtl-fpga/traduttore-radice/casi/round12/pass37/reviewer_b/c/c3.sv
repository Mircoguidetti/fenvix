module c3 #(P=3)(input clk,input [7:0] x,input [1:0] k,input we,output logic [7:0] y,output logic [7:0] z,output logic [23:0] w);
 // rom by function + memory with initial partially written
 logic [7:0] rom[16]; logic [7:0] mix[16]; initial for(int i=0;i<16;i++) begin rom[i]=8'(i*i*P+7); mix[i]=8'(255-i*5); end
 always_ff @(posedge clk) begin if(we) mix[{2'b01,k}]<=x; y<=rom[x[3:0]]; z<=mix[x[7:4]]; w<={w[15:0],x}; end
endmodule
