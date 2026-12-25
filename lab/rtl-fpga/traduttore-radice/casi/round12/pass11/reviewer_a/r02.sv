module r02(input clk, input rst, input en, input [7:0] a, output [7:0] y, z, output logic eq);
 logic [7:0] r, s, t = 3, u = 4;
 always_ff @(posedge clk or posedge rst) if (rst) r <= 0; else if (en) r <= a;
 always_ff @(posedge clk or posedge rst) if (rst) s <= 0; else if (en) s <= a;
 always_ff @(posedge clk) begin t <= a; end always_ff @(posedge clk) begin if (en) u <= a; else u <= a; end
 always_ff @(posedge clk) eq <= r / s; assign y = r / s; assign z = t ^ u;
endmodule
