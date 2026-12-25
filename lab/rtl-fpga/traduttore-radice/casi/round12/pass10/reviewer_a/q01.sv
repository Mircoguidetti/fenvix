// skid buffer + uart tx
module q01(input clk, rst, input iv, output ir, input [7:0] id, output tx);
 reg [7:0] sk; reg sv; reg [9:0] sh; reg [3:0] n; reg [2:0] dv; assign ir = !sv; wire busy = n != 0; wire go = !busy && (sv || iv);
 always @(posedge clk) begin if (rst) begin sv <= 0; n <= 0; dv <= 0; sh <= 10'h3ff; end else begin if (iv && ir && !go) begin sv <= 1; sk <= id; end if (go) begin sh <= {1'b1, sv ? sk : id, 1'b0}; n <= 10; sv <= 0; dv <= 0; end else if (busy) begin dv <= dv + 1; if (&dv) begin sh <= {1'b1, sh[9:1]}; n <= n - 1; end end end end
 assign tx = busy ? sh[0] : 1'b1; endmodule