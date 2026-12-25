module g4(input clk, rst_n, input [7:0] a, b, output logic [7:0] y, output logic [15:0] cnt, output logic tick, output logic [2:0] st);
 logic ck2, ck4, rs; logic [1:0] sy; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ck2 <= 0; else ck2 <= ~ck2; always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) ck4 <= 0; else ck4 <= ~ck4;
 always_ff @(posedge ck4 or negedge rst_n) if (!rst_n) sy <= 0; else sy <= {sy[0], 1'b1}; assign rs = sy[1];
 always_ff @(posedge ck4 or negedge rs) if (!rs) begin st <= 0; cnt <= 16'hff; end else begin st <= st + 3'(a[0]); cnt <= cnt + {8'd0, y}; end
 always_ff @(posedge clk) begin y <= ck4 ? a + b : y ^ 8'(cnt); tick <= ck2 & ~ck4; end
endmodule
