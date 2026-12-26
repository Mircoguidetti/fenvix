module lzc #(parameter W=37)(input [W-1:0] v, output logic [$clog2(W+1)-1:0] n, output logic [$clog2(W+1)-1:0] pc, output logic [W-1:0] norm, output logic odd);
 always_comb begin n=W; for(int i=W-1;i>=0;i--) if(v[i]) begin n=W-1-i; break; end end
 assign pc=$countones(v); assign norm = v<<n; assign odd=^v;
endmodule
