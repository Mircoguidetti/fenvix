
module ta10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] m[4]; always_ff @(posedge clk) m[a[1:0]]<=b; always_comb begin y=0; foreach(m[i]) if(m[i] inside {[-8'sd50:8'sd50]}) y[i]=1; end always_comb begin e=0; for(int i=0;i<4;i++) if(m[i]>=-50&&m[i]<=50) e[i]=1; end endmodule 
