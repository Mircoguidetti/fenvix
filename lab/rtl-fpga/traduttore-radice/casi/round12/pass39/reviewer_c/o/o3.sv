// configurable adder/mac precision w/ casex, signed div/mod by power, iterative sqrt, rounding shift by neg
module o3(input clk, input [2:0] op, input signed [15:0] a,b, input signed [4:0] sh, output logic signed [31:0] r, output logic [15:0] sq, output logic signed [15:0] dv, md, output logic signed [15:0] bs);
 function automatic logic [15:0] isq(input logic [31:0] v); logic [31:0] rem,root,t; rem=v; root=0; for (logic [31:0] bt=32'h4000_0000; bt!=0; bt>>=2) begin t=root+bt; root>>=1; if (rem>=t) begin rem-=t; root+=bt; end end return root[15:0]; endfunction
 always_ff @(posedge clk) begin casex ({op,a[0]}) 4'b00xx: r<=a*b; 4'b010x: r<=32'(a)+b; 4'b011x: r<={a[15:8]+b[15:8],a[7:0]+b[7:0]}; 4'b1xx1: r<=$signed({a[15],a[14:0],1'b0})-32'(b); default: r<='0; endcase sq<=isq(r); dv<=b==0?16'sd0:a/b; md<=b==0?a:a%b; bs<=sh<0?(a+(16'sd1<<<(-sh-1)))>>>(-sh):a<<<sh; end
endmodule
