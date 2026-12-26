



module e5(input clk, c, input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); struct packed {logic [7:0] x, y;} m; always_ff @(posedge clk) begin if (c) m.x <= a ** b; m.y <= a; end assign r = m; endmodule





