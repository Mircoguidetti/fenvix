module t(input clk, input [2:0] s, input [7:0] x, input [6:0] cmp, output logic [15:0] y, output [5:0] k);
 function automatic logic [15:0] dec(logic [2:0] select); // verilator no_inline_task
  logic [6:0] low; logic [8:0] high;
  case (select) 3'd0: begin low=11; high=101; end 3'd2: begin low=22; high=202; end 3'd5: begin low=55; high=505; end default: begin low=77; high=407; end endcase
  return {high,low}; endfunction
 always_ff @(posedge clk) y<=dec(s)^{x,x};
 assign k={15'h2000==15'(cmp),15'h2000!=15'(cmp),15'h2000>15'(cmp),15'h2000>=15'(cmp),15'h2000<15'(cmp),15'h2000<=15'(cmp)};
endmodule
