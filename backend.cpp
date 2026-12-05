#include "backend.h"

Backend::Backend(QObject *parent)
    : QObject{parent}
{
    serialPort = new QSerialPort(this);
    connect(serialPort,&QSerialPort::readyRead,this,&Backend::onSerialReadyRead);
    connect(serialPort,&QSerialPort::errorOccurred,this,&Backend::onErrorOccurred);

    packetsProcess = new QTimer(this);
    connect(packetsProcess,&QTimer::timeout,this,&Backend::onPacketsProcessTimeout);
    packetsProcess->setInterval(1);
    packetsProcess->start();
}

void Backend::onMainLoadCompleted()
{
    mainViewer->setTitle(QString("Test"));
    emit setQmlTittle(mainViewer->title());
}

void Backend::onSetConfiguration(QString portName, int baudRate, int dataBits, QString stopBits, QString parity)
{
    if(serialPort == NULL)
    {
        return;
    }

    serialPort->setPortName(portName);
    serialPort->setBaudRate(baudRate);
    // تنظیم Data Bits
    switch(dataBits)
    {
    case 5:
        serialPort->setDataBits(QSerialPort::Data5);
        break;
    case 6:
        serialPort->setDataBits(QSerialPort::Data6);
        break;
    case 7:
        serialPort->setDataBits(QSerialPort::Data7);
        break;
    case 8:
        serialPort->setDataBits(QSerialPort::Data8);
        break;
    default:
        serialPort->setDataBits(QSerialPort::Data8);
        break;
    }

    // تنظیم Stop Bits
    if(stopBits == "1")
        serialPort->setStopBits(QSerialPort::OneStop);
    else if(stopBits == "1.5")
        serialPort->setStopBits(QSerialPort::OneAndHalfStop);
    else if(stopBits == "2")
        serialPort->setStopBits(QSerialPort::TwoStop);
    else
        serialPort->setStopBits(QSerialPort::OneStop);

    // تنظیم Parity
    if(parity == "None")
        serialPort->setParity(QSerialPort::NoParity);
    else if(parity == "Even")
        serialPort->setParity(QSerialPort::EvenParity);
    else if(parity == "Odd")
        serialPort->setParity(QSerialPort::OddParity);
    else if(parity == "Space")
        serialPort->setParity(QSerialPort::SpaceParity);
    else if(parity == "Mark")
        serialPort->setParity(QSerialPort::MarkParity);
    else
        serialPort->setParity(QSerialPort::NoParity);

    // تنظیم Flow Control (معمولاً None)
    serialPort->setFlowControl(QSerialPort::NoFlowControl);
}

void Backend::onRequestAvailablePorts()
{
    QStringList ports;
    for(const QSerialPortInfo &port : QSerialPortInfo::availablePorts())
    {
        ports.append(port.portName());
    }

    emit availablePortsChanged(ports);
}

void Backend::onConnectDisconnectPressed()
{
    if(serialPort == NULL)
    {
        serialPort = new QSerialPort(this);
        connect(serialPort,&QSerialPort::readyRead,this,&Backend::onSerialReadyRead);
        connect(serialPort,&QSerialPort::errorOccurred,this,&Backend::onErrorOccurred);
    }

    if(serialPort->isOpen())
    {
        serialPort->close();
    }
    else
    {
        serialPort->open(QIODeviceBase::ReadWrite);
    }

    emit connectStateChaged(serialPort->isOpen());
}

void Backend::onSendData(QString _msg)
{
    if(serialPort == NULL)
    {
        return;
    }

    QByteArray sendBuffer;

    DataHeader header;

    header.startBytes = startByte;
    header.payloadSize = 0;
    header.jsonSize = _msg.size();

    sendBuffer.append((char *)&header,sizeof(DataHeader));
    sendBuffer.append(_msg.toUtf8());

    if(serialPort->isOpen())
    {
        serialPort->write(sendBuffer);
    }
}

void Backend::onSerialReadyRead()
{
    buffer.append(serialPort->readAll());
    qDebug() << "Buffer -> " << buffer;

    const int headerSize = sizeof(DataHeader);
    uint32_t syncByte = startByte;
    const QByteArray syncPattern = QByteArray::fromRawData(
        reinterpret_cast<const char*>(&syncByte),
        sizeof(syncByte)
        );

    while (true)
    {
        // 1️⃣ اگر کمتر از اندازهٔ هدر داده داریم، منتظر بمان
        if (buffer.size() < headerSize)
            return;

        // 2️⃣ پیدا کردن sync
        int startIndex = buffer.indexOf(syncPattern);
        if (startIndex < 0) {
            // اگر پیدا نشده ولی buffer خیلی بزرگ شده، کمی ازش خالی کن
            if (buffer.size() > 4096)
                buffer.remove(0, buffer.size() - 256);
            return;
        }

        // 3️⃣ حذف داده تا محل sync
        if (startIndex > 0)
            buffer.remove(0, startIndex);

        if (buffer.size() < headerSize)
            return;

        // 4️⃣ خواندن هدر
        DataHeader header;
        memcpy(&header, buffer.constData(), headerSize);

        // بررسی اینکه اندازه‌ها منطقی‌اند
        if (header.startBytes != startByte ||
            header.jsonSize > 4096 ||
            header.payloadSize > 65535)
        {
            buffer.remove(0, 1); // یک بایت رد شو و دوباره به دنبال sync بگرد
            continue;
        }

        uint32_t packetSize = headerSize + header.jsonSize + header.payloadSize;

        if (buffer.size() < packetSize)
            return;

        // 5️⃣ استخراج پکت کامل
        QByteArray packet = buffer.left(packetSize);
        packets.append(packet);
        buffer.remove(0, packetSize);
    }
}

void Backend::onPacketsProcessTimeout()
{
    if(packets.empty())
    {
        return;
    }

    uint16_t headerSize = sizeof(DataHeader);
    DataHeader *header = (DataHeader *)packets.at(0).data();
    QString jsonBody = packets.at(0).mid(headerSize,header->jsonSize);
    QJsonDocument jsonDocument = QJsonDocument::fromJson(jsonBody.toUtf8());
    QJsonObject jsonObject = jsonDocument.object();
    if(jsonObject.value("type").toInt(0) == Response)//QString("Response")
    {
        if(jsonObject.contains("temp"))
        {
            emit tempRead(jsonObject.value("temp").toDouble(-60));
        }
        if(jsonObject.contains("hum"))
        {
            emit humRead(jsonObject.value("hum").toDouble(0));
        }
    }
    emit dataReceived(jsonBody);
    packets.removeFirst();
}

void Backend::onErrorOccurred(QSerialPort::SerialPortError error)
{
    if (error == QSerialPort::NoError)
        return;

    qDebug() << "Serial Error:" << error << serialPort->errorString();

    switch (error) {
    case QSerialPort::ResourceError:        // قطع ناگهانی کابل
    case QSerialPort::DeviceNotFoundError:  // دستگاه پیدا نشد
    case QSerialPort::PermissionError:      // دسترسی قطع شد
        if (serialPort->isOpen())
            serialPort->close();
        emit connectStateChaged(false);
        break;
    default:
        break;
    }
}


Backend::~Backend()
{
}

void Backend::setViewer(QQuickView *_viewer)
{
    mainViewer = _viewer;
}

