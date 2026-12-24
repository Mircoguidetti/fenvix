// Silent error. A clocked process reads a wire and only afterwards changes, with =, the register
// that the wire is made of. The value read can only be the old one, but Verilator cuts the
// process in two and runs the second statement first.
module wire_before_blocking(input logic clk, input logic [7:0] step, output logic [7:0] seen);
  logic [7:0] count = 0;
  wire [7:0] next = count + 8'd1;
  always @(posedge clk) begin
    seen <= next;
    count = count + step;
  end
endmodule
