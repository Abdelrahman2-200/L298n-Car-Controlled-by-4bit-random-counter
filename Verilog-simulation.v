module Circuit (
  input  wire clock, reset,
  output reg  Q1, Q2, Q3, Q4,
  output wire D1, D2, D3, D4
);
  wire [1:8] net_;
  // --- D1 Logic: M1'M3 + (M3 XNOR M4) + (M1 XNOR M2) ---
  and  A1  (net_[1], ~Q1, Q3);
  xnor XN1 (net_[2], Q3, Q4);
  xnor XN2 (net_[3], Q1, Q2);
  or   OR1 (D1, net_[1], net_[2], net_[3]);
  // --- D2 Logic: M1'M2M3'M4 + M1M2'M3M4' ---
  and  AK  (net_[4], ~Q1, Q2, ~Q3, Q4);
  and  AN  (net_[5], Q1, ~Q2, Q3, ~Q4);
  or   OR2 (D2, net_[4], net_[5]);
  // --- D3 Logic: M1M2 + M3' + M4 ---
  and  AM  (net_[6], Q1, Q2);
  or   OR3 (D3, net_[6], ~Q3, Q4);
  // --- D4 Logic: M1'M2M3M4' + M1M2'M3M4' ---
  and  AZ  (net_[7], ~Q1, Q2, Q3, ~Q4);
  and  AX  (net_[8], Q1, ~Q2, Q3, ~Q4);
  or   OR4 (D4, net_[7], net_[8]);
  // --- Flip-Flop Stage (Positive Edge Clock) ---
  always @(posedge clock or posedge reset) begin
    if (reset) begin
      {Q1, Q2, Q3, Q4} <= 4'b0000;
    end else begin
      {Q1, Q2, Q3, Q4} <= {D1, D2, D3, D4};
    end
  end

endmodule
module tb;
  reg clock = 0, reset = 1;
  wire Q1, Q2, Q3, Q4, D1, D2, D3, D4;

  Circuit dut (.clock(clock), .reset(reset),
               .Q1(Q1), .Q2(Q2), .Q3(Q3), .Q4(Q4),
               .D1(D1), .D2(D2), .D3(D3), .D4(D4));

  always #5 clock = ~clock;

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb);
    $monitor("t=%0t  state=%b%b%b%b", $time, Q1, Q2, Q3, Q4);
    #12 reset = 0;
    #100 $finish;
  end
endmodule
