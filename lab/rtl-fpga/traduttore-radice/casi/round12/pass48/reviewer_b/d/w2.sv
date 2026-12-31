module t(input logic clk, rst, input logic en, input logic [7:0] d, output logic [7:0] q, output logic v); logic s; wire ar = rst | s;
  always_ff @(posedge clk) s <= rst ? 1'b0 : (q == 8'hf0);
  always_ff @(posedge clk or posedge ar) if (ar) q <= '0; else if (en) q <= q + d;
  always_ff @(posedge clk or posedge rst) if (rst) v <= 0; else v <= en;
endmodule
