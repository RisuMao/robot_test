*** Settings ***
Library         SeleniumLibrary
Library         String
Test Teardown   Close Browser

*** Variables ***
${URL}          https://www.saucedemo.com/
${BROWSER}      chrome
${USERNAME}     standard_user
${PASSWORD}     secret_sauce

*** Test Cases ***
Verify Price Calculation End To End
    [Documentation]    ทดสอบตั้งแต่เข้าเว็บจนถึงการตรวจสอบการคำนวณราคาสินค้าและภาษี
    Open Browser To Login Page
    Login To Swag Labs
    Add Products To Cart
    Proceed To Checkout Step 1
    Fill Checkout Information
    Verify Price Calculation
    Finish Checkout

*** Keywords ***
Open Browser To Login Page
    Open Browser    ${URL}    ${BROWSER}
    Maximize Browser Window
    # ปรับสปีดบอทให้ช้าลง 0.2 วินาทีต่อคำสั่ง เพื่อป้องกันปัญหาบอทพิมพ์เร็วเกินจนเว็บพัง
    Set Selenium Speed    0.2s

Login To Swag Labs
    Wait Until Element Is Visible    id=user-name    timeout=5s
    Input Text      id=user-name    ${USERNAME}
    Input Text      id=password     ${PASSWORD}
    Click Button    id=login-button

Add Products To Cart
    # รอจนกว่าหน้าสินค้าจะโหลดเสร็จ แล้วกดเพิ่มสินค้า 2 ชิ้น
    Wait Until Element Is Visible    id=add-to-cart-sauce-labs-backpack    timeout=5s
    Click Button    id=add-to-cart-sauce-labs-backpack
    Click Button    id=add-to-cart-sauce-labs-bike-light
    # กดไปที่หน้าตะกร้าสินค้า
    Click Link      css=.shopping_cart_link

Proceed To Checkout Step 1
    Wait Until Element Is Visible    id=checkout    timeout=5s
    Click Button    id=checkout

Fill Checkout Information
    Wait Until Element Is Visible    id=first-name    timeout=5s
    Input Text      id=first-name      Robot
    Input Text      id=last-name       Tester
    Input Text      id=postal-code     10110
    Click Button    id=continue
    # เช็คให้ชัวร์ว่ากด Continue แล้วทะลุมาถึงหน้า Overview แน่ๆ
    Wait Until Element Is Visible    css=.summary_info    timeout=5s

Verify Price Calculation
    # 1. ดึงราคาสินค้าแต่ละชิ้นมาบวกกัน (Calculated Subtotal)
    ${price_elements}=    Get WebElements    css=.inventory_item_price
    ${calculated_subtotal}=    Set Variable    0.0
    FOR    ${element}    IN    @{price_elements}
        ${price_text}=    Get Text    ${element}
        ${price_value}=    Remove String    ${price_text}    $
        ${calculated_subtotal}=    Evaluate    ${calculated_subtotal} + float(${price_value})
    END

    # 2. ดึงค่า Item total ที่หน้าเว็บแสดง
    ${subtotal_text}=    Get Text    css=.summary_subtotal_label
    ${displayed_subtotal}=    Fetch From Right    ${subtotal_text}    $
    ${displayed_subtotal}=    Convert To Number    ${displayed_subtotal}

    # 3. ตรวจสอบว่าราคารวมสินค้าถูกต้อง
    Should Be Equal As Numbers    ${calculated_subtotal}    ${displayed_subtotal}

    # 4. ดึงค่า Tax ที่หน้าเว็บแสดง
    ${tax_text}=    Get Text    css=.summary_tax_label
    ${tax_value}=    Fetch From Right    ${tax_text}    $
    ${tax_value}=    Convert To Number    ${tax_value}

    # 5. ดึงค่ายอดรวมสุทธิ (Total) ที่หน้าเว็บแสดง
    ${total_text}=    Get Text    css=.summary_total_label
    ${displayed_total}=    Fetch From Right    ${total_text}    $
    ${displayed_total}=    Convert To Number    ${displayed_total}

    # 6. คำนวณยอดสุทธิ (Subtotal + Tax) แล้วตรวจสอบความถูกต้อง
    ${calculated_total}=    Evaluate    ${calculated_subtotal} + ${tax_value}
    Should Be Equal As Numbers    ${calculated_total}    ${displayed_total}

Finish Checkout
    Click Button    id=finish
    Wait Until Page Contains    Thank you for your order!    timeout=5s