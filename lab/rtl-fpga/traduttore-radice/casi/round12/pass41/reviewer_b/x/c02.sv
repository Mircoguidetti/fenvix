module c02(input logic clk, rst, set, input logic [3:0] d, output logic [3:0] q); always_ff @(posedge clk or posedge rst or posedge set) if (rst) q <= 0; else if (set) q <= 4'hf; else q <= d;
endmodule
