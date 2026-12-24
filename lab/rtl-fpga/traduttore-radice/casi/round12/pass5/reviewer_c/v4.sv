interface ifc; logic [7:0] cnt; task put(input [7:0] d); /* verilator no_inline_task */ cnt <= cnt + d; endtask endinterface
module v4(input clk, input [7:0] d, output logic [7:0] y, output logic [7:0] c);
  ifc i();
  always_ff @(posedge clk) i.put(d);
  always_ff @(posedge clk) y <= i.cnt;
  assign c = i.cnt + 1;
endmodule
