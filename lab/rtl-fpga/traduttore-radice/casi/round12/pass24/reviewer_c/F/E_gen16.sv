module top(input [3:0] i, input [2:0] n, output [15:0] y, e, y2);
  for (genvar g = 0; g < 2; g++) begin : x
    logic [15:0] z;
    always_comb begin bit [3:0] p, q; logic [15:0] r; p = i; q = 4'(n); if (p inside {q}) r = 0; else r = 1; z = r; end
  end
  assign y = x[1].z; assign e = i != 4'(n);
  logic [15:0] zz;
  always_comb begin bit [3:0] p, q; logic [15:0] r; p = i; q = 4'(n); if (p inside {q}) r = 0; else r = 1; zz = r; end
  assign y2 = zz;
endmodule
