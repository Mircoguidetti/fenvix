// Silent error. A clocked process writes a counter with = and then reads a wire made from it. The
// wire is another process, so the standard allows its old value and its new one (IEEE 1800, 4.7
// and 4.8). Two models of Verilator give one each, and the translator does not warn.
module wire_after_blocking(input logic clk, input logic [7:0] step, output logic [7:0] seen);
  logic [7:0] count = 0;
  wire [7:0] next = count + 8'd1;
  always @(posedge clk) begin
    count = count + step;
    seen <= next;
  end
endmodule
