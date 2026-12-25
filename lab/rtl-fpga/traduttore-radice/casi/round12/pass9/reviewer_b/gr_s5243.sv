//C clk=2 rst_n

module t(input clk, input rst_n, input vi, input [3:0] en, input [71:0] di, output [71:0] qo, output [0:0] vo);
logic [7:0] g1, ptr1; wire [7:0] rq1 = {vi, 7'(en ^ di[3:0])};
wire [7:0] mk1 = rq1 & ~(ptr1 - 1'b1); assign g1 = |mk1 ? mk1 & -mk1 : rq1 & (~rq1 + 1'b1);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr1 <= 1; end else begin if (|g1 && en[1]) ptr1 <= {g1[6:0], g1[7]}; end
wire [71:0] w1 = di + 72'(g1); wire v1 = (|g1);
logic [71:0] r2, sk2; logic rv2, sv2; wire rdy2 = en[3];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv2 <= 0; sv2 <= 0; r2 <= 0; sk2 <= 0; end else begin if (rdy2 || !rv2) begin rv2 <= sv2 || (v1); r2 <= sv2 ? sk2 : w1; sv2 <= 1'b0; end else if ((v1) && !sv2) begin sv2 <= 1'b1; sk2 <= w1; end end
wire [71:0] w2 = r2; wire v2 = rv2;
logic [71:0] r3, sk3; logic rv3, sv3; wire rdy3 = en[0];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv3 <= 0; sv3 <= 0; r3 <= 0; sk3 <= 0; end else begin if (rdy3 || !rv3) begin rv3 <= sv3 || (v2); r3 <= sv3 ? sk3 : w2; sv3 <= 1'b0; end else if ((v2) && !sv3) begin sv3 <= 1'b1; sk3 <= w2; end end
wire [71:0] w3 = r3; wire v3 = rv3;
assign qo = w3; assign vo = v3;
endmodule
