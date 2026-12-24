interface ifc; logic [7:0] cnt; task put(input [7:0] d); /* verilator no_inline_task */ cnt = d + 1; endtask endinterface
module v5(input clk, input [7:0] d, output logic [7:0] y, output logic [7:0] c);
  ifc i();
  assign c = i.cnt + 1;
  always_comb i.put(d);
  always_ff @(posedge clk) y <= c;
endmodule
