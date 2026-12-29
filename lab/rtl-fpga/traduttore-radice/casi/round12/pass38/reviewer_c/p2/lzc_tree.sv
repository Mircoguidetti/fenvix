module lzc_n #(parameter W=8)(input logic [W-1:0] x, output logic [$clog2(W):0] n);
  if (W==2) begin assign n = {~|x, x==2'b01}; assign n[0] = x==2'b01; end
  else begin logic [$clog2(W)-1:0] a, b; lzc_n #(W/2) h(x[W-1:W/2], a), l(x[W/2-1:0], b);
    assign n = a[$clog2(W)-1] ? (b[$clog2(W)-1] ? {1'b1,{$clog2(W){1'b0}}} : {2'b01, b[$clog2(W)-2:0]}) : {1'b0, a}; end
endmodule
module lzc_tree(input logic clk, input logic [63:0] x, output logic [63:0] y, output logic [6:0] n);
  logic [6:0] c; lzc2 u(x, c); always_ff @(posedge clk) begin n <= c; y <= x << c; end
endmodule
module lzc2(input logic [63:0] x, output logic [6:0] n); 
  function automatic logic [6:0] f(logic [63:0] v); logic [6:0] r = 0; logic [63:0] t = v; if (v==0) return 7'd64;
   for (int s=32;s>0;s=s/2) if ((t >> (64-s)) == 0) begin r = r + 7'(s); t = t << s; end return r; endfunction
  assign n = f(x); endmodule
