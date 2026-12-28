module mul32(input clk, input signed [31:0] a,b, input su, output logic [63:0] p);
 logic [63:0] pp [0:32]; always_comb begin pp[0]=0; for(int i=0;i<32;i++) pp[i+1]= b[i] ? (i==31 ? pp[i]-({{32{a[31]}},a}<<i) : pp[i]+({{32{a[31]}},a}<<i)) : pp[i]; end
 always_ff @(posedge clk) p<=su?pp[32]:a*b;
endmodule
