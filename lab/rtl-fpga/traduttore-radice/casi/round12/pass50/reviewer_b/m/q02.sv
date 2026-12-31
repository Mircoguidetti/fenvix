module q02(input logic clk, rst, input logic [7:0] d, input logic v, output logic [7:0] q[3:0]);
  always_ff @(posedge clk) if (rst) q <= '{default: 8'h0}; else if (v) q <= '{q[2], q[1], q[0], d};
endmodule
