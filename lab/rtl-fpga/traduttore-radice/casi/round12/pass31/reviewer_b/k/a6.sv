module a6(input clk, input rst, input [15:0] x, input en, output logic [31:0] acc, output logic [15:0] y); // iir with shifts and saturation
 function automatic logic signed [15:0] sat(input logic signed [23:0] v); if(v>24'sd32767) return 16'sh7fff; else if(v<-24'sd32768) return 16'sh8000; return v[15:0]; endfunction
 logic signed [23:0] s1,s2; wire signed [23:0] n = $signed(x)*24'sd3 + s1 - (s2>>>2); always_ff @(posedge clk) if(rst) {s1,s2,acc}<='0; else if(en) begin s1<=(n>>>1)-s2; s2<=n; acc<=acc+{{16{y[15]}},y}; end assign y=sat(n>>>2); endmodule
