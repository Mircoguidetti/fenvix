module wdog(input logic clk, por_n, input logic [15:0] key, input logic kick, en, output logic rst_o, warn, output logic [23:0] cnt, output logic [1:0] bad);
  logic [23:0] load; logic st; logic slow; logic [7:0] div;
  always_ff @(posedge clk or negedge por_n) if (!por_n) div <= 0; else div <= div + 1;
  assign slow = div[7];
  always_ff @(posedge clk or negedge por_n)
    if (!por_n) begin cnt <= 24'd1_000_000; st <= 0; rst_o <= 0; bad <= 0; load <= 24'd1_000_000; end
    else begin
      if (kick) begin if (key == 16'h5555 && !st) st <= 1; else if (key == 16'hAAAA && st) begin st <= 0; cnt <= load; end else begin bad <= bad + (bad != 3); st <= 0; end end
      else if (en) begin if (cnt == 0) rst_o <= 1; else cnt <= cnt - 1; end
    end
  assign warn = cnt < 24'd1000;
endmodule
