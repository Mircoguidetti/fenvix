interface ifc; logic [7:0] cnt; function automatic [7:0] get(input [7:0] d); /* verilator no_inline_task */ return cnt + d; endfunction endinterface
module v1(input clk, input [7:0] d, output logic [7:0] y, output logic [7:0] c);
  ifc i();
  always_ff @(posedge clk) i.cnt <= i.cnt + d;
  always_ff @(posedge clk) y <= i.get(d);
  assign c = i.cnt;
endmodule
