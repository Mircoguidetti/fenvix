module sdiv(input logic clk, rst, start, sg, input logic [31:0] n, d, output logic [31:0] q, r, output logic done, dz, ov);
  logic [5:0] k; logic [63:0] ac; logic [31:0] dd; logic nq, nr, busy; logic [32:0] t;
  assign t = ac[63:31] - {1'b0, dd};
  always_ff @(posedge clk) begin done <= 0;
    if (rst) begin busy <= 0; k <= 0; end
    else if (start && !busy) begin busy <= 1; k <= 32; dd <= sg && d[31] ? -d : d; ac <= {32'b0, sg && n[31] ? -n : n}; nq <= sg && (n[31] ^ d[31]) && d != 0; nr <= sg && n[31]; dz <= d == 0; ov <= sg && n == 32'h8000_0000 && d == '1; end
    else if (busy) begin
      if (k == 0) begin busy <= 0; done <= 1; q <= nq ? -ac[31:0] : ac[31:0]; r <= nr ? -ac[63:32] : ac[63:32]; end
      else begin k <= k - 1; ac <= t[32] ? {ac[62:0], 1'b0} : {t[31:0], ac[30:0], 1'b1}; end
    end
  end
endmodule
