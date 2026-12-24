interface ifc; logic [7:0] cnt; function automatic [7:0] get(input [7:0] d); /* verilator no_inline_task */ return cnt + d; endfunction endinterface
module v3(input clk, input [7:0] d, output logic [7:0] y, output logic [7:0] c);
  ifc i();
  assign i.cnt = y ^ d;
  always_ff @(posedge clk) y <= i.get(d);
  assign c = i.cnt;
endmodule
