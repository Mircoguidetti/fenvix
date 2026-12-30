module c12(input logic clk, rst_n, input logic [7:0] d, input logic ld, output logic [7:0] q); always_ff @(posedge clk, negedge rst_n, posedge ld) if (!rst_n) q <= 0; else if (ld) q <= d; else q <= q + 1;
endmodule
