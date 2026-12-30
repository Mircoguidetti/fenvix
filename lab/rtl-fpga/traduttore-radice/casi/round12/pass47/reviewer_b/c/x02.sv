// what a common testbenchless design has at the start: registers with a value, memories filled by loops and functions, reset that never comes
module x02(input logic clk, input logic [3:0] a, output logic [7:0] y, z, output logic [15:0] c, output logic r, output logic [7:0] g);
  function automatic logic [7:0] f(int i); return 8'(i * i + 3); endfunction
  logic [7:0] m [16]; initial foreach (m[i]) m[i] = f(i); logic [15:0] cnt = 16'hfff0; logic [3:0] por = '1; assign r = por[3]; always_ff @(posedge clk) por <= {por[2:0], 1'b0};
  always_ff @(posedge clk) begin cnt <= r ? '0 : cnt + 1; if (a == 5) m[a] <= cnt[7:0]; y <= m[a]; end assign c = cnt, z = m[~a]; logic [7:0] gr = 8'(f(3) ^ 1); always_ff @(posedge clk) if (!r) gr <= {gr[0], gr[7:1]}; assign g = gr;
endmodule
