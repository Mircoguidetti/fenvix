// sorting + topk with functions returning structs; localparam arrays; generate recursion-ish
module tree #(int N=8, W=6)(input logic [N-1:0][W-1:0] v, output logic [W-1:0] m, output logic [$clog2(N)-1:0] i);
  if (N==2) begin assign i = v[1] > v[0]; assign m = i ? v[1] : v[0]; end
  else begin logic [W-1:0] a,b; logic [$clog2(N)-2:0] ia, ib; tree #(N/2,W) l(v[N/2-1:0], a, ia), h(v[N-1:N/2], b, ib); assign m = b>a ? b : a; assign i = b>a ? {1'b1,ib} : {1'b0,ia}; end
endmodule
module t(input logic clk, input logic [7:0][5:0] v, output logic [5:0] m, output logic [2:0] i, output logic [7:0][5:0] s, output logic [9:0] wsum);
  localparam int K[8] = '{3,1,4,1,5,9,2,6}; typedef struct packed {logic [5:0] lo, hi;} pr;
  function automatic pr cmp(logic [5:0] a, b); return a<b ? '{a,b} : '{lo:b, hi:a}; endfunction
  tree u(.v(v), .m(m), .i(i)); logic [7:0][5:0] x[9];
  always_comb begin x[0]=v; for (int r=0;r<8;r++) begin x[r+1]=x[r]; for (int k=r%2;k<7;k+=2) {x[r+1][k],x[r+1][k+1]} = cmp(x[r][k],x[r][k+1]); end end
  always_ff @(posedge clk) begin s <= x[8]; wsum <= '0; begin automatic int t = 0; foreach (K[j]) t += K[j]*v[j]; wsum <= 10'(t>>2); end end
endmodule
