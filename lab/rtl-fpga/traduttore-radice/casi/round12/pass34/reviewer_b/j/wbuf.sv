module t(input logic clk, rst, input logic push, fl, input logic [15:0] a, input logic [7:0] d, input logic [15:0] ra, output logic [7:0] q, output logic h);
 logic [15:0] ta [4]; logic [7:0] td [4]; logic [3:0] v; logic [1:0] p; always_ff @(posedge clk) if (rst | fl) begin v <= 0; p <= 0; end else if (push) begin ta[p] <= a; td[p] <= d; v[p] <= 1; p <= p + 1; end
 always_comb begin h = 0; q = 0; for (int i=0;i<4;i++) if (v[i] && ta[i] == ra) begin q = td[i]; h = 1; end end
endmodule
