// uart rx/tx with baud, old verilog-95 ports, implicit wires, negedge
module t(clk, rst_n, rx, tx, din, wr, dout, rdy, busy, ferr);
  input clk, rst_n, rx, wr; input [7:0] din; output tx, rdy, busy, ferr; output [7:0] dout; reg tx, rdy, ferr; reg [7:0] dout;
  parameter DIV = 3; reg [2:0] rc, tc; reg [3:0] rs, ts; reg [9:0] tsh; reg [7:0] rsh; reg [2:0] s;
  assign busy = ts != 0; assign bit_ = (s[2]&s[1])|(s[1]&s[0])|(s[2]&s[0]);
  always @(negedge clk or negedge rst_n) if (!rst_n) s <= 3'b111; else s <= {s[1:0], rx};
  always @(posedge clk or negedge rst_n) if (!rst_n) begin tx <= 1; ts <= 0; tc <= 0; tsh <= 10'h3ff; end else if (!busy) begin tx <= 1; if (wr) begin tsh <= {1'b1, din, 1'b0}; ts <= 10; tc <= 0; end end else if (tc == DIV) begin tc <= 0; {tsh, tx} <= {1'b1, tsh}; ts <= ts - 1; end else tc <= tc + 1;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin rs <= 0; rc <= 0; rdy <= 0; dout <= 0; ferr <= 0; rsh<=0; end else begin rdy <= 0; case (rs) 0: if (!bit_) begin rs <= 1; rc <= DIV/2; end 10: if (rc==DIV) begin rs <= 0; if (bit_) begin dout <= rsh; rdy <= 1; end else ferr <= 1; end else rc <= rc+1; default: if (rc==DIV) begin rc<=0; rs<=rs+1; if (rs!=1 || !bit_) rsh <= {bit_, rsh[7:1]}; else rs <= 0; end else rc<=rc+1; endcase end
endmodule
