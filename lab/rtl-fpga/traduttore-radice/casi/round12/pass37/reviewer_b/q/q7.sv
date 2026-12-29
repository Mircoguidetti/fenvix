// return in function within always_comb, break in search, nested begin named; two search orders; return struct
module q7(input clk,input [15:0] v,input [7:0] t,output logic [3:0] f,l,output logic ok,output logic [4:0] run);
 function automatic logic [4:0] first(input [15:0] x); for(int i=0;i<16;i++) if(x[i]) return {1'b1,4'(i)}; return 0; endfunction
 always_comb begin {ok,f}=first(v); l=0; for(int i=15;i>=0;i--) begin if(!v[i]) continue; l=4'(i); break; end end
 logic [4:0] r; always_comb begin : B r=0; for(int i=0;i<16;i++) begin if(v[i]==t[i%8]) r=r+1; else begin if(r>3) disable B; r=0; end end end always_ff @(posedge clk) run<=r;
endmodule
