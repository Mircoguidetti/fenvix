// partial constant bits/elements plus initial, latches, incomplete case
module g1(input clk,input [2:0] a,input [7:0] d,input we,input lt,output logic [7:0] q,output logic [15:0] v,output logic [7:0] l,output logic [3:0] y);
 logic [7:0] m[16]; initial begin for(int i=0;i<16;i++) m[i]=8'(i*17+3); v=16'hBEEF; end
 always_ff @(posedge clk) begin if(we) m[{1'b0,a}]<=d; q<=m[d[3:0]]; v[11:4]<=v[11:4]+d; end
 always_latch if(lt&!clk) l=d+q; always_comb begin unique case(a[1:0]) 0:y=d[3:0]; 1:y=4'd3; 2:y=v[15:12]; 3:y=v[3:0]; endcase end
endmodule
