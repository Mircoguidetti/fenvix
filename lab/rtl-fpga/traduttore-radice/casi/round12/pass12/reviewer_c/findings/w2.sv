module w2(input clk, input [7:0] a, b, input g, output logic [7:0] y, z, q);
  // the same, with the second write inside a task, and with the wire read by a function
  logic [7:0] n; wire [7:0] u = n + 8'd1; wire [7:0] u2 = u ^ 8'h0f;
  task automatic put(input [7:0] x); n = x; endtask
  function automatic [7:0] get(input [7:0] k); return u2 + k; endfunction
  always_comb begin put(a); y = get(n); put(b); z = n; end
  logic [7:0] r; wire [7:0] ur = r + 8'd1;
  always_ff @(posedge clk) begin r = a; q <= ur; r = b; end
endmodule
