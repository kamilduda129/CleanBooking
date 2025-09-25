class Admin::Manage::OrdersController < ApplicationController
  layout "admin"

  def index
    @page_title = "Manage Orders"
    @orders = [
      {
        id: "62ORD-1723773231",
        customer: "Standard",
        name: "Standard",
        purchase_date: "16 Aug 2024 -- 01:53 am",
        expiry_date: "12 Jun 2026 -- 12:00 am",
        price: "$31",
        method: "Authorize.Net",
        status: "Approved",
        expiry: "Active"
      },
      {
        id: "63ORD-1723774466",
        customer: "Standard",
        name: "Standard",
        purchase_date: "16 Aug 2024 -- 02:14 am",
        expiry_date: "16 Aug 2025 -- 12:00 am",
        price: "$12",
        method: "stripe",
        status: "Approved",
        expiry: "Active"
      },
      {
        id: "64ORD-1723774910",
        customer: "Platinum",
        name: "Platinum",
        purchase_date: "16 Aug 2024 -- 02:21 am",
        expiry_date: "16 Aug 2025 -- 12:00 am",
        price: "$30",
        method: "stripe",
        status: "Approved",
        expiry: "Active"
      },
      {
        id: "84ORD-1729035239",
        customer: "Standard",
        name: "Standard",
        purchase_date: "15 Oct 2024 -- 11:33 pm",
        expiry_date: "15 Oct 2025 -- 12:00 am",
        price: "$12",
        method: "stripe",
        status: "Approved",
        expiry: "Active"
      },
      {
        id: "101ORD-1731616024",
        customer: "Platinum",
        name: "Platinum",
        purchase_date: "14 Nov 2024 -- 08:27 pm",
        expiry_date: "14 Nov 2025 -- 12:00 am",
        price: "$30",
        method: "stripe",
        status: "Approved",
        expiry: "Active"
      }
    ]
  end
end
